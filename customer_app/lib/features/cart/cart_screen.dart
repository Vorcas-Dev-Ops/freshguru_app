import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/cart_provider.dart';
import '../../models/cart_item.dart';
import 'dart:convert';
import '../../services/api_service.dart';
import '../../providers/auth_provider.dart';

class CartScreen extends ConsumerStatefulWidget {
  final VoidCallback onBrowseVegetables;
  final VoidCallback onNavigateToOrders;

  const CartScreen({
    super.key,
    required this.onBrowseVegetables,
    required this.onNavigateToOrders,
  });

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  bool _isCheckingOut = false;

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text(
          'My Cart',
          style: TextStyle(
            color: Colors.black,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
        automaticallyImplyLeading: false,
      ),
      body: cart.isEmpty
          ? _buildEmptyState(context)
          : _buildFilledState(context, cart),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 60),
            // Illustration from assets
            Image.asset(
              'assets/images/empty_cart.png',
              height: 220,
              width: double.infinity,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                // Fallback icon if image fails to load
                return const Icon(
                  Icons.shopping_basket_outlined,
                  size: 120,
                  color: Color(0xFF2E7D32),
                );
              },
            ),
            const SizedBox(height: 30),
            const Text(
              'Fresh stock starts here',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                color: Colors.black87,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Add vegetables and share your order',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.black54,
                height: 1.4,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 40),
            // Browse Vegetables Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: widget.onBrowseVegetables,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B5E20),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Browse Vegetables',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilledState(BuildContext context, List<CartItem> cart) {
    final itemTotal = ref.watch(cartItemTotalProvider);
    final deliveryCharge = ref.watch(cartDeliveryChargeProvider);
    final savings = ref.watch(cartSavingsProvider);
    final toPay = ref.watch(cartTotalToPayProvider);
    final itemCount = ref.watch(cartItemCountProvider);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Address Section (HSR Layout Box)
                _buildAddressCard(),

                // 2. Items List Section
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Items ($itemCount)',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: Colors.black87,
                        ),
                      ),
                      GestureDetector(
                        onTap: widget.onBrowseVegetables,
                        child: const Row(
                          children: [
                            Text(
                              'Add more items',
                              style: TextStyle(
                                color: Color(0xFF1B5E20),
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(
                              Icons.add_circle_outline,
                              color: Color(0xFF1B5E20),
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Cart Items List
                Container(
                  color: Colors.white,
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: cart.length,
                    separatorBuilder: (context, index) => const Divider(height: 1, color: Color(0xFFF1F3F4)),
                    itemBuilder: (context, index) {
                      return _buildCartItemRow(context, ref, cart[index]);
                    },
                  ),
                ),

                const SizedBox(height: 20),

                // 3. Bill Details Card
                _buildBillDetailsCard(itemTotal, deliveryCharge, savings, toPay),

                const SizedBox(height: 20),

                // 4. Payment Options and Info Card
                _buildPaymentInfoCard(),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),

        // Sticky Bottom Checkout Panel
        _buildStickyBottomPanel(toPay, savings, cart),
      ],
    );
  }

  Widget _buildAddressCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3F4),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.location_on, color: Color(0xFF1B5E20), size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Delivery in...',
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () {},
                      child: const Row(
                        children: [
                          Text(
                            'Change',
                            style: TextStyle(
                              color: Color(0xFF1B5E20),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          Icon(Icons.keyboard_arrow_right, color: Color(0xFF1B5E20), size: 16),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      ref.watch(authProvider).customer?.city ?? 'Location',
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Icon(Icons.keyboard_arrow_down, color: Colors.black87, size: 20),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  ref.watch(authProvider).customer?.addressLine1 ?? 'Select your address',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItemRow(BuildContext context, WidgetRef ref, CartItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          // Image Thumbnail
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 60,
              height: 60,
              color: const Color(0xFFF8F9FA),
              child: Builder(builder: (context) {
                if (item.imageUrl.isEmpty) {
                  return Image.asset('assets/images/all_vegetables.png', fit: BoxFit.cover);
                } else if (item.imageUrl.startsWith('assets/')) {
                  return Image.asset(item.imageUrl, fit: BoxFit.cover, errorBuilder: (c, e, s) => Image.asset('assets/images/all_vegetables.png', fit: BoxFit.cover));
                } else if (item.imageUrl.startsWith('http://') || item.imageUrl.startsWith('https://')) {
                  return Image.network(item.imageUrl, fit: BoxFit.cover, errorBuilder: (c, e, s) => Image.asset('assets/images/all_vegetables.png', fit: BoxFit.cover));
                } else {
                  try {
                    var b64 = item.imageUrl.contains(',') ? item.imageUrl.split(',').last : item.imageUrl;
                    b64 = b64.replaceAll('-', '+').replaceAll('_', '/').replaceAll(RegExp(r'[^A-Za-z0-9+/=]'), '');
                    int padLength = (4 - b64.length % 4) % 4;
                    b64 = b64.padRight(b64.length + padLength, '=');
                    if (b64.isEmpty) return Image.asset('assets/images/all_vegetables.png', fit: BoxFit.cover);
                    return Image.memory(base64Decode(b64), fit: BoxFit.cover, errorBuilder: (c, e, s) => Image.asset('assets/images/all_vegetables.png', fit: BoxFit.cover));
                  } catch (e) {
                    return Image.asset('assets/images/all_vegetables.png', fit: BoxFit.cover);
                  }
                }
              }),
            ),
          ),
          const SizedBox(width: 16),

          // Name and Qty Selector
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                // - qty + Adjuster Box
                Container(
                  height: 36,
                  width: 110,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFC8E6C9), width: 1),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => ref.read(cartProvider.notifier).decreaseQuantity(item.id),
                        child: const SizedBox(
                          width: 32,
                          child: Icon(Icons.remove, color: Color(0xFF1B5E20), size: 18),
                        ),
                      ),
                      Text(
                        item.weightLabel,
                        style: const TextStyle(
                          color: Color(0xFF1B5E20),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => ref.read(cartProvider.notifier).increaseQuantity(item.id),
                        child: const SizedBox(
                          width: 32,
                          child: Icon(Icons.add, color: Color(0xFF1B5E20), size: 18),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Pricing
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹${item.totalPrice.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                  color: Colors.black87,
                ),
              ),
              if (item.originalPrice != null) ...[
                const SizedBox(height: 4),
                Text(
                  '₹${item.totalOriginalPrice.toStringAsFixed(0)}',
                  style: const TextStyle(
                    decoration: TextDecoration.lineThrough,
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBillDetailsCard(double itemTotal, double deliveryCharge, double savings, double toPay) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Bill Details',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          _buildBillRow('Item total', '₹${itemTotal.toStringAsFixed(0)}'),
          const SizedBox(height: 12),
          _buildBillRow('Delivery charge', '₹${deliveryCharge.toStringAsFixed(0)}'),
          if (savings > 0) ...[
            const SizedBox(height: 12),
            _buildBillRow(
              'Total savings',
              '-₹${savings.toStringAsFixed(0)}',
              valueColor: const Color(0xFF2E7D32),
            ),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: Color(0xFFF1F3F4)),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'To Pay',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Text(
                '₹${toPay.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBillRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.black54,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? Colors.black87,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentInfoCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9).withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFC8E6C9).withOpacity(0.5)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.flash_on, color: Color(0xFF2E7D32), size: 20),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Home delivery in 30 mins',
                  style: TextStyle(
                    color: Color(0xFF1B5E20),
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              Icon(Icons.keyboard_arrow_right, color: const Color(0xFF1B5E20).withOpacity(0.7), size: 20),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: Color(0xFFC8E6C9)),
          ),
          Row(
            children: [
              const Icon(Icons.payments_outlined, color: Color(0xFF2E7D32), size: 20),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pay on Delivery',
                      style: TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Pay via Cash/UPI on arrival',
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  minimumSize: Size.zero,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Change >',
                  style: TextStyle(
                    color: Color(0xFF1B5E20),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStickyBottomPanel(double toPay, double savings, List<CartItem> cart) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (savings > 0) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle, color: Color(0xFF2E7D32), size: 16),
                const SizedBox(width: 6),
                Text(
                  'Free Delivery & ₹${savings.toStringAsFixed(0)} saved!',
                  style: const TextStyle(
                    color: Color(0xFF2E7D32),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _isCheckingOut ? null : () async {
                setState(() => _isCheckingOut = true);
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (_) => const Center(child: CircularProgressIndicator(color: Colors.white)),
                );
                try {
                  final items = cart.map((i) => {
                    'product_id': i.name, // Using name since that's what we have
                    'qty': i.quantity * i.unitWeight, // Backend expects total kg, not number of units
                  }).toList();
                  await ref.read(apiServiceProvider).placeOrder(items, 'COD');
                  if (!mounted) return;
                  Navigator.pop(context); // close dialog
                  ref.read(cartProvider.notifier).clearCart();
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Order placed successfully!'),
                    backgroundColor: Color(0xFF1B5E20),
                  ));
                  widget.onNavigateToOrders();
                } catch (e) {
                  if (!mounted) return;
                  Navigator.pop(context); // close dialog
                  setState(() => _isCheckingOut = false);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text('Error placing order: $e'),
                    backgroundColor: Colors.red,
                  ));
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B5E20),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: _isCheckingOut
                ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text(
                    'Proceed to Pay',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
