const jwt = require('jsonwebtoken');
const asyncHandler = require('express-async-handler');
const prisma = require('../config/prisma');

const protect = asyncHandler(async (req, res, next) => {
    let token;

    if (req.headers.authorization && req.headers.authorization.startsWith('Bearer')) {
        try {
            token = req.headers.authorization.split(' ')[1];
            const decoded = jwt.verify(token, process.env.JWT_SECRET);

            // Fetch user from the flattened Auth table
            const authRecord = await prisma.auth.findUnique({
                where: { id: decoded.id }
            });

            if (authRecord) {
                req.user = {
                    id: authRecord.id,
                    mobile_number: authRecord.mobileNumber,
                    name: authRecord.name,
                    email: authRecord.email,
                    is_active: authRecord.isActive
                };

                // Extract roles from authRecord
                const roles = authRecord.roleName ? [authRecord.roleName.toLowerCase()] : [];
                req.userRoles = roles;

                if (roles.includes('customer')) {
                    req.userRole = 'customer';
                } else if (roles.includes('driver')) {
                    req.userRole = 'driver';
                } else if (roles.includes('vendor')) {
                    req.userRole = 'vendor';
                } else if (roles.includes('admin')) {
                    req.userRole = 'admin';
                } else {
                    req.userRole = 'customer'; // Fallback
                }

                return next();
            }

            res.status(401);
            throw new Error('Not authorized, user not found');
        } catch (error) {
            console.error(error);
            res.status(401);
            throw new Error('Not authorized, token failed');
        }
    }

    if (!token) {
        res.status(401);
        throw new Error('Not authorized, no token');
    }
});

const driverOnly = (req, res, next) => {
    if (req.userRole === 'driver' || (req.userRoles && req.userRoles.includes('driver'))) {
        next();
    } else {
        res.status(403);
        throw new Error('Access denied: Drivers only');
    }
};

const customerOnly = (req, res, next) => {
    if (req.userRole === 'customer' || (req.userRoles && req.userRoles.includes('customer'))) {
        next();
    } else {
        res.status(403);
        throw new Error('Access denied: Customers only');
    }
};

module.exports = { protect, driverOnly, customerOnly };
