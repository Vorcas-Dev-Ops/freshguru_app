import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import '../../models/cart_item.dart';
import '../../models/past_order.dart';
import '../../providers/cart_provider.dart';
import '../../services/api_service.dart';

final pastOrdersProvider = FutureProvider.autoDispose<List<PastOrder>>((ref) async {
  final api = ref.read(apiServiceProvider);
  final data = await api.getMyOrders();
  
  return data.map<PastOrder>((json) {
    return PastOrder(
      id: json['id'].toString(),
      deliveryDate: DateTime.parse(json['order_placed_at']),
      totalPaid: (json['grand_total_due'] as num).toDouble(),
      items: (json['items'] as List).map<CartItem>((item) {
        final minQty = item['min_order_qty'] as int;
        final qtyOrdered = item['qty_ordered'] as int; // This is total kg
        final pricePerKg = (item['price_at_order'] as num).toDouble();
        
        return CartItem(
          id: item['product_name'].toString(),
          name: item['product_name'].toString(),
          price: pricePerKg * minQty, // price per unit (e.g. 10kg)
          originalPrice: null,
          imageUrl: item['image_url']?.toString() ?? '',
          perKg: '₹${pricePerKg.toStringAsFixed(0)}/kg',
          unitWeight: minQty,
          quantity: qtyOrdered ~/ minQty, // number of units
        );
      }).toList(),
    );
  }).toList();
});

class ReorderScreen extends ConsumerStatefulWidget {
  final VoidCallback onNavigateToCart;

  const ReorderScreen({
    super.key,
    required this.onNavigateToCart,
  });

  @override
  ConsumerState<ReorderScreen> createState() => _ReorderScreenState();
}

class _ReorderScreenState extends ConsumerState<ReorderScreen> {
  DateTimeRange? _selectedDateRange;

  Widget _buildImage(String imageUrl) {
    if (imageUrl.isEmpty) {
      return Image.asset('assets/images/all_vegetables.png', fit: BoxFit.cover);
    } else if (imageUrl.startsWith('assets/')) {
      return Image.asset(imageUrl, fit: BoxFit.cover, errorBuilder: (c, e, s) => Image.asset('assets/images/all_vegetables.png', fit: BoxFit.cover));
    } else if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      return Image.network(imageUrl, fit: BoxFit.cover, errorBuilder: (c, e, s) => Image.asset('assets/images/all_vegetables.png', fit: BoxFit.cover));
    } else {
      try {
        var b64 = imageUrl.contains(',') ? imageUrl.split(',').last : imageUrl;
        b64 = b64.replaceAll('-', '+').replaceAll('_', '/').replaceAll(RegExp(r'[^A-Za-z0-9+/=]'), '');
        int padLength = (4 - b64.length % 4) % 4;
        b64 = b64.padRight(b64.length + padLength, '=');
        if (b64.isEmpty) return Image.asset('assets/images/all_vegetables.png', fit: BoxFit.cover);
        return Image.memory(base64Decode(b64), fit: BoxFit.cover, errorBuilder: (c, e, s) => Image.asset('assets/images/all_vegetables.png', fit: BoxFit.cover));
      } catch (e) {
        return Image.asset('assets/images/all_vegetables.png', fit: BoxFit.cover);
      }
    }
  }

  void _triggerReorder(PastOrder order) {
    // Add all items in the order to the cart state
    for (final item in order.items) {
      final newCartItem = CartItem(
        id: item.name, // Link by unique name just like product cards
        name: item.name,
        price: item.price, // item.price is already per unit
        originalPrice: item.originalPrice,
        imageUrl: item.imageUrl,
        perKg: item.perKg,
        unitWeight: item.unitWeight,
        quantity: item.quantity,
      );
      ref.read(cartProvider.notifier).addItem(newCartItem);
    }

    // Show a premium success Snackbar
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.shopping_cart_checkout, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Added ${order.items.length} items from past order to Cart!',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF1B5E20),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 3),
      ),
    );

    // Automatically navigate the user to the Cart tab
    widget.onNavigateToCart();
  }

  Future<void> _selectCalendarRange() async {
    // Open standard Flutter Date Range Picker, set inside active mock order timeline
    final DateTimeRange? range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2026, 1, 1),
      lastDate: DateTime(2026, 12, 31),
      initialDateRange: _selectedDateRange ?? DateTimeRange(
        start: DateTime(2026, 4, 5),
        end: DateTime(2026, 4, 15),
      ),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF1B5E20), // Selected range highlight color
              onPrimary: Colors.white, // Text color on primary
              surface: Colors.white, // Calendar modal surface background
              onSurface: Colors.black87, // Dates/text text color
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF1B5E20),
              foregroundColor: Colors.white,
              elevation: 0,
            ),
          ),
          child: child!,
        );
      },
    );

    if (range != null) {
      setState(() {
        _selectedDateRange = range;
      });
    }
  }

  void _showOrderBottomSheet(PastOrder order) {
    final formattedDate = DateFormat('MMMM d, yyyy').format(order.deliveryDate);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order on $formattedDate',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Total paid: ₹${order.totalPaid.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.check_circle, color: Color(0xFF2E7D32), size: 16),
                        SizedBox(width: 4),
                        Text(
                          'Delivered',
                          style: TextStyle(
                            color: Color(0xFF2E7D32),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Divider(height: 1, color: Color(0xFFF1F3F4)),
              ),
              // Items list
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: order.items.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = order.items[index];
                    return Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: 44,
                            height: 44,
                            color: const Color(0xFFF8F9FA),
                            child: _buildImage(item.imageUrl),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item.name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        Text(
                          'x${item.weightLabel}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              // Bottom Action Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _triggerReorder(order);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B5E20),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Reorder All Items',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterChip() {
    if (_selectedDateRange == null) return const SizedBox.shrink();
    
    final startStr = DateFormat('MMM d, yyyy').format(_selectedDateRange!.start);
    final endStr = DateFormat('MMM d, yyyy').format(_selectedDateRange!.end);
    
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFC8E6C9), width: 1.2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.date_range_rounded, color: Color(0xFF1B5E20), size: 16),
                const SizedBox(width: 8),
                Text(
                  '$startStr - $endStr',
                  style: const TextStyle(
                    color: Color(0xFF1B5E20),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedDateRange = null;
                    });
                  },
                  child: const Icon(Icons.close, color: Color(0xFF1B5E20), size: 16),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 80),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(
              Icons.calendar_month_outlined,
              size: 90,
              color: Colors.grey,
            ),
            const SizedBox(height: 24),
            const Text(
              'No orders Yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            // const Text(
            //   'Try selecting another date range or clear the filter to see all orders.',
            //   textAlign: TextAlign.center,
            //   style: TextStyle(
            //     fontSize: 14,
            //     color: Colors.black54,
            //     height: 1.4,
            //   ),
            // ),
            const SizedBox(height: 32),
            TextButton(
              onPressed: () {
                setState(() {
                  _selectedDateRange = null;
                });
              },
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF1B5E20),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0xFF1B5E20), width: 1.5),
                ),
              ),
              child: const Text(
                'Clear Date Filter',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ref.watch(pastOrdersProvider).when(
      data: (mockOrders) {
        final filteredOrders = mockOrders.where((order) {
          if (_selectedDateRange == null) return true;
          final date = order.deliveryDate;
          final normalizedDate = DateTime(date.year, date.month, date.day);
          final start = DateTime(_selectedDateRange!.start.year, _selectedDateRange!.start.month, _selectedDateRange!.start.day);
          final end = DateTime(_selectedDateRange!.end.year, _selectedDateRange!.end.month, _selectedDateRange!.end.day);
          return (normalizedDate.isAfter(start) || normalizedDate.isAtSameMomentAs(start)) &&
                 (normalizedDate.isBefore(end) || normalizedDate.isAtSameMomentAs(end));
        }).toList();

        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
          appBar: AppBar(
            backgroundColor: const Color(0xFFF8F9FA),
            elevation: 0,
            title: const Text(
              'Reorder',
              style: TextStyle(
                color: Colors.black,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: false,
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                icon: const Icon(Icons.calendar_today_outlined, color: Colors.black87),
                onPressed: _selectCalendarRange,
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: Column(
            children: [
              _buildFilterChip(),
              Expanded(
                child: filteredOrders.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: filteredOrders.length,
                        itemBuilder: (context, index) {
                          final order = filteredOrders[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 20),
                            child: _buildOrderCard(order),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
      loading: () => const Scaffold(
        backgroundColor: Color(0xFFF8F9FA),
        body: Center(child: CircularProgressIndicator(color: Color(0xFF1B5E20))),
      ),
      error: (e, st) => Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildOrderCard(PastOrder order) {
    final formattedDate = DateFormat('MMMM d, yyyy').format(order.deliveryDate);
    final displayedItems = order.items.take(2).toList();
    final remainingCount = order.items.length - displayedItems.length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3F4),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Order delivered header
          Row(
            children: [
              const Text(
                'Order delivered',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF2E7D32),
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 4),
          // Subtitle details
          Text(
            'Delivered on $formattedDate • Bill Paid : ₹${order.totalPaid.toStringAsFixed(0)}',
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black54,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),

          // Displayed items in card (up to 2)
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: displayedItems.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = displayedItems[index];
              return _buildItemRow(item.name, item.weightLabel, item.imageUrl);
            },
          ),

          if (remainingCount > 0) ...[
            const SizedBox(height: 12),
            // "+ X items" toggle link
            GestureDetector(
              onTap: () => _showOrderBottomSheet(order),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '+ $remainingCount items',
                    style: const TextStyle(
                      color: Color(0xFFD84315), // Rust / Orange color as in design
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.keyboard_arrow_down,
                    color: Color(0xFFD84315),
                    size: 18,
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),

          // Action Buttons (Download Invoice & Reorder)
          Row(
            children: [
              // Download Invoice Button
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: TextButton(
                    onPressed: () {},
                    style: TextButton.styleFrom(
                      backgroundColor: const Color(0xFFE8F5E9),
                      foregroundColor: const Color(0xFF1B5E20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Download Invoice',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Reorder Button
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => _triggerReorder(order),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1B5E20),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Reorder',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildItemRow(String name, String weightLabel, String assetPath) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 40,
            height: 40,
            color: Colors.white,
            child: _buildImage(assetPath),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Row(
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                'x$weightLabel',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
