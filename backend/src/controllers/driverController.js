const asyncHandler = require('express-async-handler');
const prisma = require('../config/prisma');
const crypto = require('crypto');

// @desc    Update order items at delivery (quantity adjustment)
// @route   PUT /api/drivers/orders/:id/adjust
// @access  Driver Only
const adjustOrderItems = asyncHandler(async (req, res) => {
    const { adjustments } = req.body; // Array of { product_id, qty_delivered, reason }
    const order_id = req.params.id; // Assume this matches orderId

    if (!adjustments || !Array.isArray(adjustments)) {
        res.status(400);
        throw new Error('Adjustments array is required');
    }

    const orderRow = await prisma.orders.findFirst({
        where: { orderId: order_id }
    });

    if (!orderRow) {
        res.status(404);
        throw new Error('Order not found');
    }

    let recalculated_total = 0;
    const prev_balance = parseFloat(orderRow.previousBalanceCarried || 0);
    const orderItems = orderRow.items || [];

    for (const adj of adjustments) {
        const item = orderItems.find(i => i.productId === adj.product_id);

        if (!item) {
            throw new Error(`Item with product ID ${adj.product_id} not found in this order`);
        }

        const qtyOrdered = item.quantity;
        const difference = qtyOrdered - adj.qty_delivered;

        // Return or consume stock
        if (difference !== 0) {
            await prisma.products.updateMany({
                where: { id: adj.product_id }, // Assuming product id in products table
                data: {
                    stockAvailable: {
                        increment: difference
                    }
                }
            });
        }

        const itemPrice = parseFloat(item.price);
        const newTotal = itemPrice * adj.qty_delivered;

        item.quantity = adj.qty_delivered;
        item.driverAdjustmentReason = adj.reason || '';
        item.invoiceItemsTotal = newTotal;
    }

    // Recalculate totals
    for (const item of orderItems) {
        recalculated_total += parseFloat(item.price) * item.quantity;
    }

    const new_grand_total = recalculated_total + prev_balance;

    // Update all rows with new totals
    await prisma.orders.updateMany({
        where: { orderId: order_id },
        data: {
            items: orderItems,
            subtotal: recalculated_total,
            total: recalculated_total,
            grandTotalDue: new_grand_total
        }
    });

    res.json({
        message: 'Order adjusted successfully',
        final_order_total: recalculated_total,
        grand_total_due: new_grand_total
    });
});

// @desc    Complete delivery with POD and Payment
// @route   POST /api/drivers/orders/:id/complete
// @access  Driver Only
const completeDelivery = asyncHandler(async (req, res) => {
    const { pod_signature, pod_photo, amount_collected, collection_mode } = req.body;
    const order_id = req.params.id; // Assume orderId
    const driver_user_id = req.user.id;

    // 1. Get Order
    const orderRow = await prisma.orders.findFirst({
        where: { orderId: order_id }
    });

    if (!orderRow) {
        res.status(404);
        throw new Error('Order not found');
    }

    const firstItem = orderRow;
    const customer_auth_id = firstItem.customerAuthId;
    const vendor_profile_id = firstItem.vendorProfileId;

    if (!vendor_profile_id) {
        throw new Error('Vendor profile not linked to this order');
    }

    const amtCollected = amount_collected ? parseFloat(amount_collected) : 0.00;

    // 2. Create Payment Transaction in flat Orders table by updating existing row(s)
    if (amtCollected > 0) {
        await prisma.orders.updateMany({
            where: { orderId: order_id },
            data: {
                amount: amtCollected,
                paymentMethod: collection_mode || 'Cash',
                paymentStatus: 'Success',
                transactionReference: 'TXN-' + Math.floor(100000 + Math.random() * 900000),
                paymentTransactionsCreatedAt: new Date()
            }
        });
    }

    // 3. Update Vendor wallet balance
    const vendorRecords = await prisma.vendors.findMany({
        where: { vendorProfileId: vendor_profile_id }
    });

    if (!vendorRecords || vendorRecords.length === 0) {
        throw new Error('Vendor profile not found');
    }
    
    const vp = vendorRecords[0];

    const latestWallet = await prisma.wallet.findFirst({
        where: { vendorProfileId: vendor_profile_id },
        orderBy: { createdAt: 'desc' }
    });
    const previous_balance = latestWallet ? parseFloat(latestWallet.walletBalance || 0) : 0;
    const final_amt = parseFloat(firstItem.total);
    const new_balance = previous_balance + final_amt - amtCollected;

    // 4. Create Wallet transaction records in flat Wallet table
    // Debit for delivery
    await prisma.wallet.create({
        data: {
            walletId: crypto.randomUUID(),
            authId: customer_auth_id,
            amount: final_amt,
            type: 'Debit',
            description: `Invoice ${firstItem.invoiceNumber} Delivery`,
            createdAt: new Date(),
            vendorProfileId: vendor_profile_id,
            walletBalance: new_balance // Just saving the snapshot balance
        }
    });

    // Credit for payment
    if (amtCollected > 0) {
        await prisma.wallet.create({
            data: {
                walletId: crypto.randomUUID(),
                authId: customer_auth_id,
                amount: amtCollected,
                type: 'Credit',
                description: `Payment for Invoice ${firstItem.invoiceNumber}`,
                createdAt: new Date(),
                vendorProfileId: vendor_profile_id,
                walletBalance: new_balance // Just saving the snapshot balance
            }
        });
    }

    // 5. Mark Order as Delivered
    await prisma.orders.updateMany({
        where: { orderId: order_id },
        data: {
            status: 'Delivered'
        }
    });

    res.json({
        message: 'Delivery completed and ledger updated',
        new_balance: new_balance
    });
});

module.exports = {
    adjustOrderItems,
    completeDelivery,
};
