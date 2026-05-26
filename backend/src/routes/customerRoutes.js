const express = require('express');
const router = express.Router();
const {
    getCustomerProfile,
    updateCustomerProfile,
} = require('../controllers/customerController');
const { protect, customerOnly } = require('../middleware/authMiddleware');

router.get('/profile', protect, customerOnly, getCustomerProfile);
router.put('/profile', protect, customerOnly, updateCustomerProfile);

module.exports = router;
