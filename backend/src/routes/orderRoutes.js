const express = require('express');
const router = express.Router();
const {
    placeOrder,
    addItemsToOrder,
    getMyOrders,
    getOrderById,
} = require('../controllers/orderController');
const { protect, customerOnly } = require('../middleware/authMiddleware');

router.post('/', protect, customerOnly, placeOrder);
router.get('/my-orders', protect, customerOnly, getMyOrders);
router.get('/:id', protect, getOrderById);
router.put('/:id/add-on', protect, customerOnly, addItemsToOrder);

module.exports = router;
