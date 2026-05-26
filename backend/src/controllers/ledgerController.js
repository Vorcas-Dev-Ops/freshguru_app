const asyncHandler = require('express-async-handler');
const prisma = require('../config/prisma');

// @desc    Get customer ledger
// @route   GET /api/ledger/my-ledger
// @access  Customer Only
const getMyLedger = asyncHandler(async (req, res) => {
    const userId = req.user.id;

    const latestWallet = await prisma.wallet.findFirst({
        where: { authId: userId },
        orderBy: { createdAt: 'desc' }
    });
    let outstanding_balance = latestWallet ? parseFloat(latestWallet.walletBalance || 0) : 0;

    // Fetch Wallet transactions for this user directly from Wallet table
    const userTransactions = await prisma.wallet.findMany({
        where: {
            authId: userId
        },
        orderBy: {
            createdAt: 'desc'
        }
    });

    const formattedTransactions = userTransactions.map(t => {
        return {
            id: t.id,
            customer_id: t.authId,
            transaction_type: t.type === 'Credit' ? 'CREDIT' : 'DEBIT',
            amount: parseFloat(t.amount),
            running_balance: parseFloat(t.walletBalance || 0), // Use snapshot if available
            created_at: t.createdAt
        };
    });

    res.json({
        outstanding_balance,
        transactions: formattedTransactions,
    });
});

module.exports = {
    getMyLedger,
};
