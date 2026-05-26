const asyncHandler = require('express-async-handler');
const prisma = require('../config/prisma');

// @desc    Get current route for driver
// @route   GET /api/routes/my-route
// @access  Driver Only
const getMyRoute = asyncHandler(async (req, res) => {
    // Find all Orders that are in active statuses
    const activeOrders = await prisma.orders.findMany({
        where: {
            status: {
                in: ['Pending', 'Approved', 'Packed', 'Routed', 'OutForDelivery']
            }
        },
        orderBy: {
            createdAt: 'asc'
        }
    });

    if (activeOrders.length === 0) {
        return res.json({ message: 'No active route assigned for today' });
    }

    const stops = [];
    for (let i = 0; i < activeOrders.length; i++) {
        const inv = activeOrders[i];

        // Lookup Vendor_profile for this customer
        let vendorData = {};
        if (inv.vendorProfileId) {
            const vpRecords = await prisma.vendors.findMany({
                where: { vendorProfileId: inv.vendorProfileId }
            });
            if (vpRecords && vpRecords.length > 0) {
                vendorData = vpRecords[0];
            }
        }

        stops.push({
            id: inv.orderId,
            customer_id: inv.customerAuthId,
            route_id: 'route-mock-uuid',
            stop_sequence: i + 1,
            status: inv.status,
            payment_type: inv.paymentMethod || 'COD',
            initial_total: parseFloat(inv.total),
            final_order_total: inv.status === 'Delivered' ? parseFloat(inv.total) : null,
            previous_balance_carried: parseFloat(inv.previousBalanceCarried || 0),
            grand_total_due: parseFloat(inv.grandTotalDue || 0),
            order_placed_at: inv.createdAt,
            business_name: vendorData.businessName || 'Fresh Guru Partner',
            latitude: vendorData.latitude ? parseFloat(vendorData.latitude) : 12.9716,
            longitude: vendorData.longitude ? parseFloat(vendorData.longitude) : 77.5946,
            shop_image: vendorData.shopImage || null
        });
    }

    res.json({
        id: 'route-mock-uuid',
        driver_id: req.user.id,
        route_date: new Date().toISOString().split('T')[0],
        status: 'InProgress',
        stops: stops
    });
});

// @desc    Trigger Nightly Dispatch (Clustering Logic - Internal/Admin Service)
// @route   POST /api/routes/dispatch
// @access  Admin/Internal (Simulated for now)
const triggerDispatch = asyncHandler(async (req, res) => {
    // Get distinct orders with Pending or Approved status
    const pendingOrders = await prisma.orders.findMany({
        where: {
            status: {
                in: ['Pending', 'Approved']
            }
        }
    });

    let count = 0;

    for (const order of pendingOrders) {
        // Update order status
        await prisma.orders.update({
            where: { id: order.id },
            data: { status: 'Packed' }
        });
        count++;
    }

    res.json({
        message: `Dispatched routes successfully`,
        count
    });
});

module.exports = {
    getMyRoute,
    triggerDispatch,
};
