const asyncHandler = require('express-async-handler');
const prisma = require('../config/prisma'); 
const crypto = require('crypto');

// @desc    Place a new order
// @route   POST /api/orders
// @access  Customer Only
const placeOrder = asyncHandler(async (req, res) => {
    const { items, payment_type } = req.body;
    const customer_id = req.user.id;

    if (!items || items.length === 0) {
        res.status(400);
        throw new Error('No items in order');
    }

    // Fetch vendor profile for outstanding balance
    const vendorRecords = await prisma.vendors.findMany({
        where: { authId: customer_id }
    });
    if (!vendorRecords || vendorRecords.length === 0) {
        res.status(400);
        throw new Error('Customer vendor profile not found');
    }

    const vp = vendorRecords[0];

    const latestWallet = await prisma.wallet.findFirst({
        where: { authId: customer_id },
        orderBy: { createdAt: 'desc' }
    });
    const previous_balance = latestWallet ? parseFloat(latestWallet.walletBalance || 0) : 0;

    let subtotal = 0;
    const orderItemsData = [];

    // Validate products and calculate total
    for (const item of items) {
        let product = null;
        try {
            product = await prisma.products.findUnique({
                where: { id: item.product_id } 
            });
        } catch (e) {
            // Might not be a UUID, ignore
        }

        if (!product) {
            product = await prisma.products.findFirst({
                where: { productName: item.product_id }
            });
        }

        if (!product) {
            res.status(400);
            throw new Error(`Product ${item.product_id} not found`);
        }

        if (item.qty < product.minOrderQty) {
            res.status(400);
            throw new Error(`Product ${product.productName} below MOQ of ${product.minOrderQty}`);
        }
        if (product.stockAvailable < item.qty) {
            res.status(400);
            throw new Error(`Product ${product.productName} out of stock`);
        }

        const itemTotal = parseFloat(product.price) * item.qty;
        subtotal += itemTotal;

        orderItemsData.push({
            productId: product.id,
            productName: product.productName,
            quantity: item.qty,
            price: parseFloat(product.price),
            invoiceItemsTotal: itemTotal,
            driverAdjustmentReason: ''
        });
    }

    const grand_total_due = subtotal + previous_balance;
    const invoiceNumber = 'INV-' + Math.floor(100000 + Math.random() * 900000);
    const orderId = crypto.randomUUID();
    const createdAt = new Date();

    // Create single Order record
    const orderRow = await prisma.orders.create({
        data: {
            orderId: orderId,
            customerAuthId: customer_id,
            vendorProfileId: vp.vendorProfileId,
            invoiceNumber: invoiceNumber,
            status: 'Pending',
            subtotal: subtotal,
            total: subtotal,
            previousBalanceCarried: previous_balance,
            grandTotalDue: grand_total_due,
            createdAt: createdAt,
            items: orderItemsData,
            amount: 0,
            paymentMethod: payment_type || 'COD',
            paymentTransactionsStatus: 'Pending',
            paymentTransactionsCreatedAt: createdAt,
            paymentTransactionsOrderId: orderId,
            transactionReference: ''
        }
    });

    for (const itemData of orderItemsData) {
        // Update stock
        await prisma.products.update({
            where: { id: itemData.productId },
            data: {
                stockAvailable: {
                    decrement: itemData.quantity
                }
            }
        });
    }

    const firstOrderRow = orderRow;

    res.status(201).json({
        id: firstOrderRow.orderId,
        customer_id: firstOrderRow.customerAuthId,
        status: firstOrderRow.status,
        payment_type: payment_type || 'COD',
        initial_total: parseFloat(firstOrderRow.total),
        previous_balance_carried: parseFloat(firstOrderRow.previousBalanceCarried),
        grand_total_due: parseFloat(firstOrderRow.grandTotalDue),
        order_placed_at: firstOrderRow.createdAt
    });
});

// @desc    Add items to an existing order (Add-on logic)
// @route   PUT /api/orders/:id/add-on
// @access  Customer Only
const addItemsToOrder = asyncHandler(async (req, res) => {
    const { items } = req.body;
    const order_id = req.params.id;

    const now = new Date();
    if (now.getHours() >= 22) {
        res.status(400);
        throw new Error('Cutoff time reached (10:00 PM). No more add-ons allowed.');
    }

    const orderRow = await prisma.orders.findFirst({
        where: { orderId: order_id }
    });

    if (!orderRow) {
        res.status(404);
        throw new Error('Order not found');
    }

    if (!['Pending', 'Approved', 'Packed'].includes(orderRow.status)) {
        res.status(400);
        throw new Error('Order is already out for delivery or completed');
    }

    let extra_total = 0;
    const currentItems = orderRow.items || [];

    for (const item of items) {
        const product = await prisma.products.findUnique({
            where: { id: item.product_id }
        });

        if (!product) throw new Error(`Product ${item.product_id} not found`);
        if (product.stockAvailable < item.qty) throw new Error(`Product ${product.productName} out of stock`);

        const itemTotal = parseFloat(product.price) * item.qty;
        extra_total += itemTotal;

        const existingItemIndex = currentItems.findIndex(i => i.productId === item.product_id);

        if (existingItemIndex !== -1) {
            currentItems[existingItemIndex].quantity += item.qty;
            currentItems[existingItemIndex].invoiceItemsTotal = parseFloat(currentItems[existingItemIndex].invoiceItemsTotal) + itemTotal;
        } else {
            currentItems.push({
                productId: product.id,
                productName: product.productName,
                quantity: item.qty,
                price: parseFloat(product.price),
                invoiceItemsTotal: itemTotal,
                driverAdjustmentReason: ''
            });
        }

        await prisma.products.update({
            where: { id: item.product_id },
            data: {
                stockAvailable: {
                    decrement: item.qty
                }
            }
        });
    }

    const updatedTotal = parseFloat(orderRow.total) + extra_total;
    const updatedGrandTotal = parseFloat(orderRow.grandTotalDue) + extra_total;

    await prisma.orders.updateMany({
        where: { orderId: order_id },
        data: {
            items: currentItems,
            subtotal: updatedTotal,
            total: updatedTotal,
            grandTotalDue: updatedGrandTotal
        }
    });

    res.json({ message: 'Items added to order successfully' });
});

// @desc    Get customer orders
// @route   GET /api/orders/my-orders
// @access  Customer Only
const getMyOrders = asyncHandler(async (req, res) => {
    // Get unique orders for this customer
    const orders = await prisma.orders.findMany({
        where: { customerAuthId: req.user.id },
        orderBy: { createdAt: 'desc' },
        take: 5
    });

    const formattedOrders = await Promise.all(orders.map(async inv => {
        const orderItems = inv.items || [];

        const items = await Promise.all(orderItems.map(async item => {
            let product = null;
            try {
                product = await prisma.products.findUnique({ where: { id: item.productId } });
            } catch(e) {}
            if(!product) {
                product = await prisma.products.findFirst({ where: { productName: item.productName } });
            }
            return {
                product_id: item.productId,
                product_name: product ? product.productName : item.productName,
                price_at_order: parseFloat(item.price),
                qty_ordered: item.quantity,
                invoice_items_total: parseFloat(item.invoiceItemsTotal),
                image_url: product ? product.productImage : '',
                min_order_qty: product ? product.minOrderQty : 1
            };
        }));

        return {
            id: inv.orderId,
            customer_id: inv.customerAuthId,
            status: inv.status,
            payment_type: inv.paymentMethod || 'COD',
            initial_total: parseFloat(inv.total),
            previous_balance_carried: parseFloat(inv.previousBalanceCarried || 0),
            grand_total_due: parseFloat(inv.grandTotalDue || 0),
            order_placed_at: inv.createdAt,
            items: items
        };
    }));

    res.json(formattedOrders);
});

// @desc    Get order details
// @route   GET /api/orders/:id
// @access  Protected
const getOrderById = asyncHandler(async (req, res) => {
    const orderRow = await prisma.orders.findFirst({
        where: { orderId: req.params.id }
    });

    if (!orderRow) {
        res.status(404);
        throw new Error('Order not found');
    }

    const orderItems = orderRow.items || [];

    const formattedItems = orderItems.map((item, idx) => ({
        id: `${orderRow.orderId}-item-${idx}`,
        order_id: orderRow.orderId,
        product_id: item.productId,
        product_name: item.productName,
        price_at_order: parseFloat(item.price),
        qty_ordered: item.quantity,
        qty_delivered: item.quantity, // qty_delivered mapping logic here if any
        driver_adjustment_reason: item.driverAdjustmentReason || ''
    }));

    res.json({
        id: orderRow.orderId,
        customer_id: orderRow.customerAuthId,
        status: orderRow.status,
        payment_type: orderRow.paymentMethod || 'COD',
        initial_total: parseFloat(orderRow.total),
        previous_balance_carried: parseFloat(orderRow.previousBalanceCarried || 0),
        grand_total_due: parseFloat(orderRow.grandTotalDue || 0),
        order_placed_at: orderRow.createdAt,
        items: formattedItems
    });
});

module.exports = {
    placeOrder,
    addItemsToOrder,
    getMyOrders,
    getOrderById,
};
