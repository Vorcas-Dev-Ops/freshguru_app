import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import '../../providers/auth_provider.dart';

class OrderDetailScreen extends ConsumerWidget {
  final String orderId;
  final String dateStr;
  final double itemTotal;
  final double deliveryCharge;
  final double savings;
  final double totalPaid;
  final List<Map<String, dynamic>> items;
  final bool isDelivered;

  const OrderDetailScreen({
    super.key,
    required this.orderId,
    required this.dateStr,
    required this.itemTotal,
    required this.deliveryCharge,
    required this.savings,
    required this.totalPaid,
    required this.items,
    required this.isDelivered,
  });

  Widget _buildImage(String imageUrl) {
    if (imageUrl.isEmpty) {
      return Image.asset('assets/vegetables/potato.png', fit: BoxFit.cover);
    } else if (imageUrl.startsWith('assets/')) {
      return Image.asset(imageUrl, fit: BoxFit.cover, errorBuilder: (c, e, s) => Image.asset('assets/vegetables/potato.png', fit: BoxFit.cover));
    } else if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      return Image.network(imageUrl, fit: BoxFit.cover, errorBuilder: (c, e, s) => Image.asset('assets/vegetables/potato.png', fit: BoxFit.cover));
    } else {
      try {
        var b64 = imageUrl.contains(',') ? imageUrl.split(',').last : imageUrl;
        b64 = b64.replaceAll('-', '+').replaceAll('_', '/').replaceAll(RegExp(r'[^A-Za-z0-9+/=]'), '');
        int padLength = (4 - b64.length % 4) % 4;
        b64 = b64.padRight(b64.length + padLength, '=');
        if (b64.isEmpty) return Image.asset('assets/vegetables/potato.png', fit: BoxFit.cover);
        return Image.memory(base64Decode(b64), fit: BoxFit.cover, errorBuilder: (c, e, s) => Image.asset('assets/vegetables/potato.png', fit: BoxFit.cover));
      } catch (e) {
        return Image.asset('assets/vegetables/potato.png', fit: BoxFit.cover);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customer = ref.watch(authProvider).customer;

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order #$orderId',
              style: const TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              dateStr,
              style: const TextStyle(
                color: Colors.black45,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Delivering to Card
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Delivering to',
                    style: TextStyle(
                      color: Colors.black.withOpacity(0.4),
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        customer?.city ?? 'Location',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey[700], size: 20),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    customer?.addressLine1 ?? 'Select your address',
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            // 2. Delivery Status Stepper
            if (!isDelivered)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '6:00 PM – 7:00 PM',
                      style: TextStyle(
                        color: Color(0xFF1B5E20),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Estimated delivery between',
                      style: TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 24),
                    
                    // Horizontal Stepper
                    Row(
                      children: [
                        _buildStepperNode('Order Placed', '9:30 AM', true, true),
                        _buildStepperLine(true),
                        _buildStepperNode('Packed', '1:15 PM', false, true),
                        _buildStepperLine(false),
                        _buildStepperNode('Dispatched', '6:40 PM', false, false),
                        _buildStepperLine(false),
                        _buildStepperNode('In Transit', '-', false, false),
                      ],
                    ),
                  ],
                ),
              ),

            // 3. Items list
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: Text(
                'Items (${items.length})',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),

            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: items.length,
              separatorBuilder: (context, index) => const Divider(color: Colors.black12, height: 1),
              itemBuilder: (context, index) {
                final item = items[index];
                final double price = item['price'];
                final double? originalPrice = item['originalPrice'];

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: 48,
                          height: 48,
                          color: const Color(0xFFF5F5F5),
                          child: _buildImage(item['imageUrl'] ?? ''),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['name'],
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'x${item['weightLabel']}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.grey,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '₹ ${price.toInt()}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1B5E20),
                            ),
                          ),
                          if (originalPrice != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              '₹ ${originalPrice.toInt()}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                                decoration: TextDecoration.lineThrough,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),

            // 4. Bill Details Card
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Bill Details',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildBillRow('Item total', '₹ ${itemTotal.toInt()}'),
                  const SizedBox(height: 10),
                  _buildBillRow('Delivery fee', '₹ ${deliveryCharge.toInt()}'),
                  if (savings > 0) ...[
                    const SizedBox(height: 10),
                    _buildBillRow('Savings', '-₹ ${savings.toInt()}', isSavings: true),
                  ],
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(color: Colors.black12, height: 1),
                  ),
                  _buildBillRow('Grand Total', '₹ ${totalPaid.toInt()}', isGrandTotal: true),
                ],
              ),
            ),

            // 5. Download Invoice Button
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).clearSnackBars();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Row(
                        children: [
                          Icon(Icons.check_circle_rounded, color: Colors.white),
                          SizedBox(width: 12),
                          Text(
                            'Invoice downloaded successfully!',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      backgroundColor: const Color(0xFF1B5E20),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE8F5E9),
                  foregroundColor: const Color(0xFF1B5E20),
                  elevation: 0,
                  side: const BorderSide(color: Color(0xFFC8E6C9), width: 1.2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Download Invoice',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            // 6. Payment method
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Payment method',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pay on Delivery(POD)',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black.withOpacity(0.6),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepperNode(String label, String time, bool isCompleted, bool isLineNextCompleted) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: isCompleted ? const Color(0xFF1B5E20) : Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: isLineNextCompleted ? const Color(0xFF1B5E20) : Colors.grey[300]!,
                width: 2,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            time,
            style: const TextStyle(
              fontSize: 9,
              color: Colors.black45,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepperLine(bool isCompleted) {
    return Container(
      width: 28,
      height: 2,
      margin: const EdgeInsets.only(bottom: 24),
      color: isCompleted ? const Color(0xFF1B5E20) : Colors.grey[300]!,
    );
  }

  Widget _buildBillRow(String label, String value, {bool isSavings = false, bool isGrandTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isGrandTotal ? 16 : 14,
            fontWeight: isGrandTotal ? FontWeight.bold : FontWeight.w500,
            color: isSavings ? const Color(0xFF1B5E20) : (isGrandTotal ? Colors.black87 : Colors.black54),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isGrandTotal ? 18 : 14,
            fontWeight: FontWeight.bold,
            color: isSavings ? const Color(0xFF1B5E20) : Colors.black87,
          ),
        ),
      ],
    );
  }
}
