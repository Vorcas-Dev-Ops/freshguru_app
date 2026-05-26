const express = require('express');
const router = express.Router();
const {
    getMyRoute,
    triggerDispatch,
} = require('../controllers/routeController');
const { protect, driverOnly } = require('../middleware/authMiddleware');

router.get('/my-route', protect, driverOnly, getMyRoute);
router.post('/dispatch', triggerDispatch); // Simplified internal/admin trigger

module.exports = router;
