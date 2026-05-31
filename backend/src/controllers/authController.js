const asyncHandler = require('express-async-handler');
const prisma = require('../config/prisma');
const { generateToken } = require('../utils/helpers');
const crypto = require('crypto');

// Helper to find AUTH record by mobile_number
async function findAuthByMobile(mobile_number) {
    return await prisma.auth.findFirst({
        where: { mobileNumber: mobile_number }
    });
}

// Helper to get or create Vendor child table for an AUTH record
async function getOrCreateVendorProfile(authId) {
    const existingVendor = await prisma.vendors.findFirst({
        where: { authId: authId }
    });

    if (existingVendor) {
        return existingVendor;
    }

    const vp = await prisma.vendors.create({
        data: {
            authId: authId,
            vendorProfileId: crypto.randomUUID(),
            businessName: '',
            isApproved: false,
            addressLine1: 'Primary Address',
            city: 'Default City',
            state: 'Default State',
            postalCode: '000000',
            vendorAddressesVendorProfileId: crypto.randomUUID()
        }
    });
    return vp;
}

// Helper to construct a backward-compatible Customer payload
async function getCustomerPayload(authRecord) {
    const vendorRecord = await getOrCreateVendorProfile(authRecord.id);

    const latestWallet = await prisma.wallet.findFirst({
        where: { authId: authRecord.id },
        orderBy: { createdAt: 'desc' }
    });

    return {
        id: authRecord.id,
        mobile_number: authRecord.mobileNumber,
        name: authRecord.name || null,
        email: authRecord.email || null,
        referral_code: authRecord.referralCode || null,
        business_name: vendorRecord.businessName || '',
        shop_image: vendorRecord.shopImage || null,
        address_line1: vendorRecord.addressLine1 || '',
        city: vendorRecord.city || '',
        state: vendorRecord.state || '',
        postal_code: vendorRecord.postalCode || '',
        latitude: vendorRecord.latitude ? parseFloat(vendorRecord.latitude) : null,
        longitude: vendorRecord.longitude ? parseFloat(vendorRecord.longitude) : null,
        zone_id: null,
        category: null,
        is_approved: vendorRecord.isApproved || false,
        current_outstanding_balance: latestWallet ? parseFloat(latestWallet.walletBalance || 0) : 0
    };
}

// Helper to construct a backward-compatible Driver payload
function getDriverPayload(authRecord) {
    return {
        id: authRecord.id,
        mobile_number: authRecord.mobileNumber,
        name: authRecord.name || null,
        is_active: authRecord.isActive !== undefined ? authRecord.isActive : true
    };
}

// @desc    Auth customer & get token (Mock OTP)
const authCustomer = asyncHandler(async (req, res) => {
    const { mobile_number, otp } = req.body;

    if (otp !== '1234') {
        res.status(401);
        throw new Error('Invalid OTP');
    }

    let authRecord = await findAuthByMobile(mobile_number);

    if (!authRecord) {
        authRecord = await prisma.auth.create({
            data: {
                authId: crypto.randomUUID(),
                mobileNumber: mobile_number,
                name: null,
                email: null,
                isActive: true,
                roleName: 'CUSTOMER',
                token: '',
                platform: 'WEB',
                refreshTokensToken: '',
                expiresAt: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000), // 30 days
                userRolesAuthId: crypto.randomUUID(),
                deviceTokensAuthId: crypto.randomUUID(),
                refreshTokensAuthId: crypto.randomUUID()
            }
        });
    }

    const payload = await getCustomerPayload(authRecord);

    res.json({
        ...payload,
        token: generateToken(authRecord.id),
    });
});

// @desc    Register a new customer
const registerCustomer = asyncHandler(async (req, res) => {
    const { mobile_number, business_name, shop_image, latitude, longitude } = req.body;

    try {
        const existing = await findAuthByMobile(mobile_number);
        if (existing) {
            res.status(400);
            throw new Error('Customer already exists');
        }

        const authRecord = await prisma.auth.create({
            data: {
                authId: crypto.randomUUID(),
                mobileNumber: mobile_number,
                name: null,
                email: null,
                isActive: true,
                roleName: 'CUSTOMER',
                token: '',
                platform: 'WEB',
                refreshTokensToken: '',
                expiresAt: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000),
                userRolesAuthId: crypto.randomUUID(),
                deviceTokensAuthId: crypto.randomUUID(),
                refreshTokensAuthId: crypto.randomUUID()
            }
        });

        await prisma.vendors.create({
            data: {
                authId: authRecord.id,
                vendorProfileId: crypto.randomUUID(),
                businessName: business_name || '',
                shopImage: shop_image || null,
                isApproved: false,
                addressLine1: 'Primary Address',
                city: 'Default City',
                state: 'Default State',
                postalCode: '000000',
                latitude: latitude ? parseFloat(latitude) : null,
                longitude: longitude ? parseFloat(longitude) : null,
                vendorAddressesVendorProfileId: crypto.randomUUID()
            }
        });

        const payload = await getCustomerPayload(authRecord);

        res.status(201).json({
            ...payload,
            token: generateToken(authRecord.id),
        });
    } catch (error) {
        if (error.message === 'Customer already exists') throw error;
        throw error;
    }
});

// @desc    Auth driver & get token (Mock OTP)
const authDriver = asyncHandler(async (req, res) => {
    const { mobile_number, otp } = req.body;

    if (otp !== '1234') {
        res.status(401);
        throw new Error('Invalid OTP');
    }

    let authRecord = await findAuthByMobile(mobile_number);

    if (!authRecord) {
        res.status(404);
        throw new Error('Mobile number not registered. Please contact support to register.');
    }

    if (authRecord.roleName !== 'DRIVER') {
        res.status(403);
        throw new Error('This number is not registered as a Driver.');
    }

    const payload = getDriverPayload(authRecord);

    res.json({
        ...payload,
        token: generateToken(authRecord.id),
    });
});

// @desc    Register a new driver
const registerDriver = asyncHandler(async (req, res) => {
    const { mobile_number, name, license_photo, vehicle_rc } = req.body;

    try {
        const existing = await findAuthByMobile(mobile_number);
        if (existing) {
            res.status(400);
            throw new Error('Driver already exists');
        }

        const authRecord = await prisma.auth.create({
            data: {
                authId: crypto.randomUUID(),
                mobileNumber: mobile_number,
                name: name || null,
                email: null,
                isActive: true,
                roleName: 'DRIVER',
                token: '',
                platform: 'WEB',
                refreshTokensToken: '',
                expiresAt: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000),
                userRolesAuthId: crypto.randomUUID(),
                deviceTokensAuthId: crypto.randomUUID(),
                refreshTokensAuthId: crypto.randomUUID()
            }
        });

        const payload = getDriverPayload(authRecord);

        res.status(201).json({
            ...payload,
            token: generateToken(authRecord.id),
        });
    } catch (error) {
        if (error.message === 'Driver already exists') throw error;
        throw error;
    }
});

// @desc    Check if driver exists and is valid
const checkDriver = asyncHandler(async (req, res) => {
    const { mobile_number } = req.body;

    let authRecord = await findAuthByMobile(mobile_number);

    if (!authRecord) {
        res.status(404);
        throw new Error('Mobile number not registered. Please contact support to register.');
    }

    if (authRecord.roleName !== 'DRIVER') {
        res.status(403);
        throw new Error('This number is not registered as a Driver.');
    }

    res.json({ success: true, message: 'Driver verified' });
});

module.exports = {
    authCustomer,
    registerCustomer,
    authDriver,
    registerDriver,
    checkDriver,
};
