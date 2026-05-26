const asyncHandler = require('express-async-handler');
const prisma = require('../config/prisma');
const crypto = require('crypto');

// Helper to get or create Vendor for an AUTH record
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
async function getCustomerPayload(authId) {
    const authRecord = await prisma.auth.findUnique({
        where: { id: authId }
    });
    if (!authRecord) return null;

    let currentAuthRecord = authRecord;
    if (!currentAuthRecord.referralCode) {
        let code = '';
        let isUnique = false;
        while (!isUnique) {
            code = Array.from({length: 5}, () => 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'[Math.floor(Math.random() * 36)]).join('');
            const exists = await prisma.auth.findUnique({ where: { referralCode: code } });
            if (!exists) {
                isUnique = true;
            }
        }
        currentAuthRecord = await prisma.auth.update({
            where: { id: authId },
            data: { referralCode: code }
        });
    }

    const referralsData = await prisma.rewards.findMany({
        where: { referrerId: authId }
    });
    
    let formattedReferrals = [];
    if (referralsData.length > 0) {
        const refereeIds = referralsData.map(r => r.refereeId);
        const referees = await prisma.auth.findMany({
            where: { id: { in: refereeIds } },
            select: { id: true, name: true, createdAt: true }
        });
        const refereeMap = {};
        referees.forEach(r => refereeMap[r.id] = r);

        formattedReferrals = referralsData.map(r => {
            const referee = refereeMap[r.refereeId];
            return {
                name: referee ? referee.name || 'Anonymous' : 'Anonymous',
                joinDate: referee ? referee.createdAt : r.referralsCreatedAt,
                reward: r.rewardGiven ? '500 Coins' : 'Pending'
            };
        });
    }

    const vendorRecord = await getOrCreateVendorProfile(authId);

    const latestWallet = await prisma.wallet.findFirst({
        where: { authId: authId },
        orderBy: { createdAt: 'desc' }
    });

    return {
        id: currentAuthRecord.id,
        mobile_number: currentAuthRecord.mobileNumber,
        name: currentAuthRecord.name || null,
        email: currentAuthRecord.email || null,
        referral_code: currentAuthRecord.referralCode,
        referrals: formattedReferrals,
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

// @desc    Get customer profile
// @route   GET /api/customers/profile
// @access  Customer Only
const getCustomerProfile = asyncHandler(async (req, res) => {
    const customer = await getCustomerPayload(req.user.id);

    if (customer) {
        res.json(customer);
    } else {
        res.status(404);
        throw new Error('Customer not found');
    }
});

// @desc    Update customer profile (Partial Update)
// @route   PUT /api/customers/profile
// @access  Customer Only
const updateCustomerProfile = asyncHandler(async (req, res) => {
    const { name, email, business_name, shop_image, latitude, longitude, address_line1, city, state, postal_code } = req.body;
    const userId = req.user.id;

    // 1. Update AUTH table
    const authRecord = await prisma.auth.findUnique({
        where: { id: userId }
    });

    if (!authRecord) {
        res.status(404);
        throw new Error('User not found');
    }

    const updateAuthData = {};
    if (name !== undefined) updateAuthData.name = name;
    if (email !== undefined) updateAuthData.email = email;

    if (Object.keys(updateAuthData).length > 0) {
        await prisma.auth.update({
            where: { id: userId },
            data: updateAuthData
        });
    }

    // 2. Fetch/Upsert Vendor child tables
    const vendorRecord = await getOrCreateVendorProfile(userId);

    const updateVendorData = {};
    if (business_name !== undefined) updateVendorData.businessName = business_name;
    if (shop_image !== undefined) updateVendorData.shopImage = shop_image;
    if (address_line1 !== undefined) updateVendorData.addressLine1 = address_line1;
    if (city !== undefined) updateVendorData.city = city;
    if (state !== undefined) updateVendorData.state = state;
    if (postal_code !== undefined) updateVendorData.postalCode = postal_code;
    if (latitude !== undefined) updateVendorData.latitude = latitude ? parseFloat(latitude) : null;
    if (longitude !== undefined) updateVendorData.longitude = longitude ? parseFloat(longitude) : null;

    if (Object.keys(updateVendorData).length > 0) {
        // Any change to shop details requires re-approval
        updateVendorData.isApproved = false;

        await prisma.vendors.update({
            where: { id: vendorRecord.id },
            data: updateVendorData
        });
    }

    const updatedCustomer = await getCustomerPayload(userId);
    res.json(updatedCustomer);
});

module.exports = {
    getCustomerProfile,
    updateCustomerProfile,
};
