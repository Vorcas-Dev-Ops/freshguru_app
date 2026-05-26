import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/profile_provider.dart';
import '../../providers/auth_provider.dart';
import '../auth/register_screen.dart';
import 'basic_details_screen.dart';
import 'shop_details_screen.dart';
import 'my_orders_screen.dart';
import 'referral_and_earn_screen.dart';
import 'notification_screen.dart';
import 'help_and_support_screen.dart';
import 'terms_and_privacy_screen.dart';

class ProfileScreen extends ConsumerWidget {
  final VoidCallback onNavigateToOrders;

  const ProfileScreen({
    super.key,
    required this.onNavigateToOrders,
  });

  Widget _buildCartoonAvatar() {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: ClipOval(
        child: Stack(
          children: [
            // 1. Pinkish background
            Container(color: const Color(0xFFBA68C8)), // Lavender pink
            
            // 2. Purple shirt shoulders at bottom
            Positioned(
              bottom: 0,
              left: 4,
              right: 4,
              child: Container(
                height: 28,
                decoration: const BoxDecoration(
                  color: Color(0xFF8E24AA), // Darker violet
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
              ),
            ),
            
            // 3. Head (Orange/peach skin)
            Positioned(
              top: 14,
              left: 20,
              right: 20,
              child: Container(
                height: 34,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFCC80), // Soft peach skin color
                  shape: BoxShape.circle,
                ),
              ),
            ),

            // 4. Hair (Dark violet/indigo)
            Positioned(
              top: 10,
              left: 22,
              right: 22,
              child: Container(
                height: 12,
                decoration: const BoxDecoration(
                  color: Color(0xFF4A148C), // Deep deep purple
                  borderRadius: BorderRadius.vertical(top: Radius.circular(6)),
                ),
              ),
            ),

            // 5. Beard & Moustache (Crimson purple/maroon)
            Positioned(
              top: 30,
              left: 18,
              right: 18,
              child: Container(
                height: 18,
                decoration: const BoxDecoration(
                  color: Color(0xFF880E4F), // Maroon/deep red-purple for beard
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(12),
                    bottomRight: Radius.circular(12),
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(4),
                  ),
                ),
              ),
            ),
            
            // 6. Smaller face overlay to show beard surrounding face
            Positioned(
              top: 20,
              left: 24,
              right: 24,
              child: Container(
                height: 16,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFCC80), // Skin color overlay
                  shape: BoxShape.circle,
                ),
              ),
            ),

            // 7. Hair strand/fringe details
            Positioned(
              top: 12,
              left: 32,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFF4A148C),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text(
            'Confirm Logout',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text('Are you sure you want to log out of Fresh Guru?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext); // Close the dialog
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Logged out successfully!'),
                      backgroundColor: Colors.black87,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  );
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const RegisterScreen()),
                    (route) => false,
                  );
                }
              },
              child: const Text(
                'Logout',
                style: TextStyle(color: Color(0xFFD84315), fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsyncValue = ref.watch(customerProfileProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAFAFA),
        elevation: 0,
        title: const Text(
          'Profile',
          style: TextStyle(
            color: Colors.black,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        automaticallyImplyLeading: false,
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Aswin Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9), // Mint green
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFC8E6C9), width: 1.2),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      _buildCartoonAvatar(),
                      const SizedBox(width: 16),
                      profileAsyncValue.when(
                        data: (profile) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile['name'] ?? 'Fresh Guru User',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              profile['mobile_number'] ?? '',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.black.withOpacity(0.6),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        loading: () => const CircularProgressIndicator(color: Color(0xFF2E7D32)),
                        error: (err, stack) => const Text('Error loading profile'),
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(color: Color(0xFFC8E6C9), height: 1),
                  ),
                  Row(
                    children: [
                      // Coins block
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Color(0xFF2E7D32),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.monetization_on_rounded, color: Color(0xFFFFD700), size: 20),
                          ),
                          const SizedBox(width: 8),
                          profileAsyncValue.when(
                            data: (profile) => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  profile['current_outstanding_balance']?.toString() ?? '0',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                Text(
                                  'My Coins',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.black.withOpacity(0.5),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            loading: () => const SizedBox(),
                            error: (_, __) => const SizedBox(),
                          ),
                        ],
                      ),
                      const Spacer(),
                      // Rewards capsule button
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1B5E20), // Deep green
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('🎁', style: TextStyle(fontSize: 14)),
                            SizedBox(width: 6),
                            Text(
                              '2 Rewards Available',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Business section
            _buildMenuSection('Business', [
              _buildMenuItem(
                icon: Icons.badge_outlined,
                title: 'Basic Details',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const BasicDetailsScreen()),
                  );
                },
              ),
              _buildMenuItem(
                icon: Icons.storefront_outlined,
                title: 'Shop Details',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ShopDetailsScreen()),
                  );
                },
              ),
            ]),
            const SizedBox(height: 20),

            // Orders section
            _buildMenuSection('Orders', [
              _buildMenuItem(
                icon: Icons.inventory_2_outlined,
                title: 'My Orders',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const MyOrdersScreen()),
                  );
                },
              ),
            ]),
            const SizedBox(height: 20),

            // Rewards section
            _buildMenuSection('Rewards', [
              _buildMenuItem(
                icon: Icons.card_giftcard_rounded,
                title: 'Referal & Earn',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ReferralAndEarnScreen()),
                  );
                },
              ),
            ]),
            const SizedBox(height: 20),

            // Preferences section
            _buildMenuSection('Preferences', [
              _buildMenuItem(
                icon: Icons.notifications_none_rounded,
                title: 'Notification',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const NotificationScreen()),
                  );
                },
              ),
            ]),
            const SizedBox(height: 20),

            // Support & Legal section
            _buildMenuSection('Support & Legal', [
              _buildMenuItem(
                icon: Icons.headset_mic_outlined,
                title: 'Help & Support',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const HelpAndSupportScreen()),
                  );
                },
              ),
              _buildMenuItem(
                icon: Icons.lock_outline_rounded,
                title: 'Terms & Privacy',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const TermsAndPrivacyScreen()),
                  );
                },
              ),
            ]),
            const SizedBox(height: 20),

            // Logout section
            _buildMenuSection('', [
              _buildMenuItem(
                icon: Icons.logout_rounded,
                title: 'Logout',
                onTap: () => _showLogoutDialog(context, ref),
              ),
            ]),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuSection(String header, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (header.isNotEmpty) ...[
          Text(
            header,
            style: TextStyle(
              fontSize: 14,
              color: Colors.black.withOpacity(0.45),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
        ],
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF1F3F4), // Premium light grey container background
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: List.generate(items.length * 2 - 1, (index) {
              if (index.isOdd) {
                return const Divider(height: 1, color: Colors.black12, indent: 52);
              }
              return items[index ~/ 2];
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(
          color: Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.black87, size: 24),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: Colors.black38,
        size: 24,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }
}
