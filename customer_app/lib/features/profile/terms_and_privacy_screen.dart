import 'package:flutter/material.dart';

class TermsAndPrivacyScreen extends StatelessWidget {
  const TermsAndPrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAFAFA),
        elevation: 0,
        title: const Text(
          'Terms & Privacy',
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFC8E6C9)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.shield_rounded, color: Color(0xFF2E7D32), size: 32),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your Data is Secure',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color(0xFF1B5E20),
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'We use industry-standard encryption to protect your data.',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF2E7D32),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            _buildSection(
              title: '1. Terms of Service',
              content: 'By accessing and using the Fresh Guru application, you agree to comply with our business terms. Fresh Guru provides B2B services connecting local vendors with organic vegetable supplies. You agree that all orders placed are for business purposes. The minimum order quantities are strict, and partial cancellations are only allowed at the time of delivery upon inspection.',
            ),
            const SizedBox(height: 24),
            _buildSection(
              title: '2. Privacy Policy',
              content: 'We collect essential business information including your shop name, GST number (if applicable), and location to facilitate delivery. We do not sell your data to third parties. Your location is strictly used by our delivery partners to reach your shop.',
            ),
            const SizedBox(height: 24),
            _buildSection(
              title: '3. Payment Terms',
              content: 'We accept Cash on Delivery (COD) and Online Payments. Any pending balances from previous deliveries will be carried forward as "Previous Balance" and added to your next invoice. Failure to clear balances may result in account suspension.',
            ),
            const SizedBox(height: 24),
            _buildSection(
              title: '4. Refund Policy',
              content: 'Refunds are initiated if the delivered products do not match our quality standards at the time of delivery. Once the delivery agent confirms the return, the adjusted amount is credited to your Fresh Guru wallet within 24 hours, which can be used in subsequent orders.',
            ),
            const SizedBox(height: 40),
            Center(
              child: Text(
                'Last Updated: May 2026\nFresh Guru Pvt Ltd.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black.withOpacity(0.4),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required String content}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          content,
          style: const TextStyle(
            fontSize: 15,
            color: Colors.black54,
            height: 1.6,
          ),
        ),
      ],
    );
  }
}
