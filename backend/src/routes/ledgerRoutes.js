const express = require('express');
const router = express.Router();
const { getMyLedger } = require('../controllers/ledgerController');
const { protect, customerOnly } = require('../middleware/authMiddleware');

router.get('/my-ledger', protect, customerOnly, getMyLedger);

module.exports = router;
