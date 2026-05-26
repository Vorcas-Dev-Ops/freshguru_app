const express = require('express');
const router = express.Router();
const {
    adjustOrderItems,
    completeDelivery,
} = require('../controllers/driverController');
const { protect, driverOnly } = require('../middleware/authMiddleware');

router.put('/orders/:id/adjust', protect, driverOnly, adjustOrderItems);
router.post('/orders/:id/complete', protect, driverOnly, completeDelivery);

module.exports = router;
