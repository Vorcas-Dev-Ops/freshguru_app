import 'package:flutter/material.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAFAFA),
        elevation: 0,
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildNotificationItem(
            icon: Icons.local_shipping_rounded,
            title: 'Order Delivered Successfully',
            message: 'Your order #INV-211698 has been delivered to your shop.',
            time: '2 mins ago',
            isUnread: true,
            iconColor: Colors.blue,
            bgColor: Colors.blue.shade50,
          ),
          const SizedBox(height: 16),
          _buildNotificationItem(
            icon: Icons.local_offer_rounded,
            title: 'Special Weekend Offer! 🎉',
            message: 'Get 10% off on all organic vegetables this weekend. Apply code: FRESH10',
            time: '2 hours ago',
            isUnread: true,
            iconColor: const Color(0xFFE65100), // Deep orange
            bgColor: const Color(0xFFFFF3E0),
          ),
          const SizedBox(height: 16),
          _buildNotificationItem(
            icon: Icons.check_circle_rounded,
            title: 'Order Confirmed',
            message: 'Your order #INV-211698 has been confirmed and is being packed.',
            time: 'Yesterday',
            isUnread: false,
            iconColor: const Color(0xFF2E7D32),
            bgColor: const Color(0xFFE8F5E9),
          ),
          const SizedBox(height: 16),
          _buildNotificationItem(
            icon: Icons.account_balance_wallet_rounded,
            title: '500 Coins Credited',
            message: 'Your referral bonus of 500 Fresh Coins has been added to your wallet.',
            time: '2 days ago',
            isUnread: false,
            iconColor: const Color(0xFFFFB300),
            bgColor: const Color(0xFFFFF8E1),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem({
    required IconData icon,
    required String title,
    required String message,
    required String time,
    required bool isUnread,
    required Color iconColor,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isUnread ? Colors.white : const Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUnread ? Colors.grey.shade300 : Colors.transparent,
        ),
        boxShadow: isUnread
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                )
              ]
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontWeight: isUnread ? FontWeight.bold : FontWeight.w600,
                          fontSize: 16,
                          color: isUnread ? Colors.black87 : Colors.black54,
                        ),
                      ),
                    ),
                    if (isUnread)
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(top: 6, left: 8),
                        decoration: const BoxDecoration(
                          color: Color(0xFFE53935), // Red dot
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 14,
                    color: isUnread ? Colors.black87 : Colors.black45,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  time,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
