const express = require('express');
const router = express.Router();
const {
    authCustomer,
    registerCustomer,
    authDriver,
    registerDriver,
} = require('../controllers/authController');

router.post('/customer/login', authCustomer);
router.post('/customer/register', registerCustomer);
router.post('/driver/login', authDriver);
router.post('/driver/register', registerDriver);

module.exports = router;
