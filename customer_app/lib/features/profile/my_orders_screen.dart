import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/api_service.dart';
import 'order_details_screen.dart';

class MyOrdersScreen extends ConsumerStatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  ConsumerState<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends ConsumerState<MyOrdersScreen> {
  DateTime? _fromDate;
  DateTime? _toDate;
  bool _isLoading = true;

  // Track expanded state for each past order card
  final Map<String, bool> _expandedOrders = {};

  Map<String, dynamic>? _liveOrder;
  List<Map<String, dynamic>> _orderHistory = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadOrders();
    });
  }

  Future<void> _loadOrders() async {
    try {
      final apiService = ref.read(apiServiceProvider);
      final orders = await apiService.getMyOrders();
      
      Map<String, dynamic>? liveOrder;
      List<Map<String, dynamic>> history = [];

      for (var order in orders) {
        final DateTime dt = DateTime.parse(order['order_placed_at']);
        final String dateStr = DateFormat('MMM d, yyyy • h:mm a').format(dt);
        final String shortDateStr = DateFormat('MMM d, yyyy').format(dt);
        
        final List<Map<String, dynamic>> formattedItems = (order['items'] as List).map((item) {
          String imgUrl = item['image_url']?.toString() ?? '';
          if (imgUrl.isEmpty) imgUrl = 'assets/vegetables/potato.png';
          
          return {
            'id': item['product_id'],
            'name': item['product_name'],
            'imageUrl': imgUrl,
            'weightLabel': '${item['qty_ordered']}kg',
            'price': (item['invoice_items_total'] as num).toDouble(),
            'originalPrice': (item['invoice_items_total'] as num).toDouble(),
          };
        }).toList();

        String shortId = order['id'].toString();
        if (shortId.contains('-')) {
          shortId = shortId.split('-')[0].toUpperCase();
        }

        final parsedOrder = {
          'id': shortId,
          'fullId': order['id'],
          'date': dt,
          'dateStr': dateStr,
          'shortDateStr': shortDateStr,
          'totalPaid': (order['grand_total_due'] as num).toDouble() > 0 ? (order['grand_total_due'] as num).toDouble() : (order['initial_total'] as num).toDouble(),
          'itemTotal': (order['initial_total'] as num).toDouble(),
          'deliveryCharge': 0.0,
          'savings': 0.0,
          'paymentMethod': order['payment_type'] == 'COD' ? 'Pay on Delivery' : order['payment_type'],
          'estimatedTime': '6:00 PM – 7:00 PM',
          'items': formattedItems,
          'status': order['status']
        };

        if (['Pending', 'Approved', 'Packed', 'Dispatched'].contains(order['status'])) {
          if (liveOrder == null) {
            liveOrder = parsedOrder;
          } else {
            history.add(parsedOrder);
          }
        } else {
          history.add(parsedOrder);
        }
      }

      setState(() {
        _liveOrder = liveOrder;
        _orderHistory = history;
        _isLoading = false;
      });

    } catch (e) {
      print("Error loading orders: $e");
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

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

  Future<void> _selectFromDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _fromDate ?? DateTime(2026, 4, 15),
      firstDate: DateTime(2026, 1, 1),
      lastDate: DateTime(2026, 12, 31),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF1B5E20),
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _fromDate = picked;
      });
    }
  }

  Future<void> _selectToDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _toDate ?? DateTime(2026, 4, 15),
      firstDate: _fromDate ?? DateTime(2026, 1, 1),
      lastDate: DateTime(2026, 12, 31),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF1B5E20),
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _toDate = picked;
      });
    }
  }

  void _clearFilters() {
    setState(() {
      _fromDate = null;
      _toDate = null;
    });
  }

  List<Map<String, dynamic>> _getFilteredHistory() {
    if (_fromDate == null || _toDate == null) {
      return _orderHistory;
    }
    // Clean time to compare only dates
    final fromDateOnly = DateTime(_fromDate!.year, _fromDate!.month, _fromDate!.day);
    final toDateOnly = DateTime(_toDate!.year, _toDate!.month, _toDate!.day).add(const Duration(days: 1));

    return _orderHistory.where((order) {
      final orderDate = order['date'] as DateTime;
      return orderDate.isAfter(fromDateOnly) && orderDate.isBefore(toDateOnly);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredHistory = _getFilteredHistory();
    final bool isFilterActive = _fromDate != null || _toDate != null;

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'My Orders',
          style: TextStyle(
            color: Colors.black,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today_outlined, color: Colors.black87),
            onPressed: () {
              // Open date selector trigger
              _selectFromDate(context);
            },
          ),
        ],
      ),
      body: _isLoading ? const Center(child: CircularProgressIndicator(color: Color(0xFF1B5E20))) : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date Selectors Header Card
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _selectFromDate(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F3F4),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _fromDate != null ? const Color(0xFF1B5E20) : Colors.transparent,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today_rounded, size: 16, color: Color(0xFF1B5E20)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _fromDate == null ? 'From Date' : DateFormat('MMM d, yyyy').format(_fromDate!),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: _fromDate == null ? Colors.black45 : Colors.black87,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _selectToDate(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F3F4),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _toDate != null ? const Color(0xFF1B5E20) : Colors.transparent,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today_rounded, size: 16, color: Color(0xFF1B5E20)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _toDate == null ? 'To Date' : DateFormat('MMM d, yyyy').format(_toDate!),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: _toDate == null ? Colors.black45 : Colors.black87,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (isFilterActive) ...[
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Filtered Order History',
                        style: TextStyle(
                          fontSize: 13,
                          color: const Color(0xFF1B5E20),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      GestureDetector(
                        onTap: _clearFilters,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFEBEE),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.close_rounded, size: 14, color: Colors.red),
                              SizedBox(width: 4),
                              Text(
                                'Clear Date Filters',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Main scrolling view
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Only show Live Orders if date filters are empty or matches live order date
                  if (!isFilterActive && _liveOrder != null) ...[
                    const SizedBox(height: 10),
                    const Text(
                      'Live Orders',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.black54,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildActiveOrderCard(),
                    const SizedBox(height: 20),
                  ],

                  // Order History header
                  const Text(
                    'Order history',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black54,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),

                  if (filteredHistory.isEmpty)
                    _buildEmptyState()
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredHistory.length,
                      itemBuilder: (context, index) {
                        return _buildHistoryOrderCard(filteredHistory[index]);
                      },
                    ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveOrderCard() {
    if (_liveOrder == null) return const SizedBox();
    final List<dynamic> allItems = _liveOrder!['items'];
    final bool isExpanded = _expandedOrders['live'] ?? false;
    // By default show 2 items, if expanded show all
    final displayedItems = isExpanded ? allItems : allItems.take(2).toList();
    final remainingCount = allItems.length - displayedItems.length;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OrderDetailScreen(
              orderId: _liveOrder!['id'],
              dateStr: _liveOrder!['dateStr'],
              itemTotal: _liveOrder!['itemTotal'],
              deliveryCharge: _liveOrder!['deliveryCharge'],
              savings: _liveOrder!['savings'],
              totalPaid: _liveOrder!['totalPaid'],
              items: List<Map<String, dynamic>>.from(allItems),
              isDelivered: false,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey[200]!),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Order',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1B5E20),
                  ),
                ),
                Text(
                  '₹ ${_liveOrder!['totalPaid'].toInt()}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _liveOrder!['dateStr'],
                  style: const TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w500),
                ),
                Text(
                  _liveOrder!['paymentMethod'] ?? 'COD',
                  style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Displayed items in this order
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: displayedItems.length,
              itemBuilder: (context, idx) {
                final item = displayedItems[idx];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: 32,
                          height: 32,
                          color: const Color(0xFFF5F5F5),
                          child: _buildImage(item['imageUrl'] ?? ''),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${item['name']} x${item['weightLabel']}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            if (remainingCount > 0)
              GestureDetector(
                onTap: () {
                  setState(() {
                    _expandedOrders['live'] = true;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Text(
                        '+ $remainingCount items',
                        style: const TextStyle(
                          color: Color(0xFFD84315),
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFFD84315), size: 16),
                    ],
                  ),
                ),
              )
            else if (isExpanded)
              GestureDetector(
                onTap: () {
                  setState(() {
                    _expandedOrders['live'] = false;
                  });
                },
                child: const Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Text(
                        'Show less',
                        style: TextStyle(
                          color: Color(0xFFD84315),
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.keyboard_arrow_up_rounded, color: Color(0xFFD84315), size: 16),
                    ],
                  ),
                ),
              ),

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(color: Colors.black12, height: 1),
            ),

            // Estimated Delivery time slot
            Text(
              _liveOrder!['estimatedTime'],
              style: const TextStyle(
                color: Color(0xFF1B5E20),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Estimated delivery between',
              style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryOrderCard(Map<String, dynamic> order) {
    final String orderId = order['id'].toString();
    final List<dynamic> allItems = order['items'];
    final bool isExpanded = _expandedOrders[orderId] ?? false;
    final displayedItems = isExpanded ? allItems : allItems.take(2).toList();
    final remainingCount = allItems.length - displayedItems.length;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OrderDetailScreen(
              orderId: orderId,
              dateStr: order['dateStr'],
              itemTotal: order['itemTotal'],
              deliveryCharge: order['deliveryCharge'],
              savings: order['savings'],
              totalPaid: order['totalPaid'],
              items: List<Map<String, dynamic>>.from(allItems),
              isDelivered: true,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F3F4), // Muted grey card fill matching screenshot
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  order['status'] == 'Cancelled' ? 'Order Cancelled' : 'Order Delivered',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: order['status'] == 'Cancelled' ? Colors.red[800] : Colors.black87,
                  ),
                ),
                const SizedBox(width: 6),
                if (order['status'] != 'Cancelled')
                  const Icon(Icons.check_circle_rounded, color: Color(0xFF1B5E20), size: 18)
                else
                  const Icon(Icons.cancel_rounded, color: Colors.red, size: 18),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${order['status'] == 'Cancelled' ? 'Cancelled on' : 'Delivered on'} ${order['shortDateStr']} • Bill Paid : ₹${order['totalPaid'].toInt()}',
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),

            // Items list
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: displayedItems.length,
              itemBuilder: (context, idx) {
                final item = displayedItems[idx];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: 32,
                          height: 32,
                          color: const Color(0xFFE8F5E9),
                          child: _buildImage(item['imageUrl'] ?? ''),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${item['name']} x${item['weightLabel']}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            if (remainingCount > 0)
              GestureDetector(
                onTap: () {
                  setState(() {
                    _expandedOrders[orderId] = true;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Text(
                        '+ $remainingCount items',
                        style: const TextStyle(
                          color: Color(0xFFD84315),
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFFD84315), size: 16),
                    ],
                  ),
                ),
              )
            else if (isExpanded)
              GestureDetector(
                onTap: () {
                  setState(() {
                    _expandedOrders[orderId] = false;
                  });
                },
                child: const Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Text(
                        'Show less',
                        style: TextStyle(
                          color: Color(0xFFD84315),
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.keyboard_arrow_up_rounded, color: Color(0xFFD84315), size: 16),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.calendar_today_rounded,
            size: 64,
            color: Colors.grey,
          ),
          const SizedBox(height: 16),
          const Text(
            'No orders in this range',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Try selecting a wider date range to find past completed orders.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.black45,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _clearFilters,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1B5E20),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              elevation: 0,
            ),
            child: const Text(
              'Clear Date Filter',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
