const prisma = require('./src/config/prisma.js');
const crypto = require('crypto');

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

async function main() {
  const auth = await prisma.auth.findFirst({ orderBy: { createdAt: 'desc' } });
  const payload = await getCustomerPayload(auth.id);
  console.log(payload);
}

main().catch(console.error).finally(() => prisma.$disconnect());
