import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/cart_provider.dart';
import '../../models/cart_item.dart';
import '../cart/cart_screen.dart';
import '../reorder/reorder_screen.dart';
import '../profile/profile_screen.dart';
import '../profile/order_details_screen.dart';
import '../profile/my_orders_screen.dart';
import '../../services/api_service.dart';
import '../../models/product.dart';
import '../../providers/auth_provider.dart';
import 'dart:convert';

final categoriesProvider = FutureProvider<List<dynamic>>((ref) async {
  final api = ref.read(apiServiceProvider);
  return api.getCategories();
});

final productsProvider = FutureProvider<List<Product>>((ref) async {
  final api = ref.read(apiServiceProvider);
  return api.getProducts();
});

final activeOrderProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final api = ref.read(apiServiceProvider);
  try {
    final orders = await api.getMyOrders();
    for (var order in orders) {
      if (['Pending', 'Approved', 'Packed', 'Dispatched'].contains(order['status'])) {
        return order;
      }
    }
  } catch (e) {
    // Ignore error, just return null
  }
  return null;
});

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedTabIndex = 0; // 0 for Vegetables, 1 for Groceries
  int _bottomNavIndex = 0;
  String _selectedCategory = 'All Vegetables';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatExactPrice(double val) {
    return val % 1 == 0 ? val.toInt().toString() : val.toStringAsFixed(2).replaceAll(RegExp(r'0*$'), '').replaceAll(RegExp(r'\.$'), '');
  }

  Widget _buildCartButton(String name, double actualPricePerKg, int minOrderQty, String imageUrl) {
    final cartItems = ref.watch(cartProvider);
    final cartItemIndex = cartItems.indexWhere((item) => item.name == name);
    final isInCart = cartItemIndex >= 0;

    if (isInCart) {
      final cartItem = cartItems[cartItemIndex];
      return Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFE8F5E9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFC8E6C9), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: () => ref.read(cartProvider.notifier).decreaseQuantity(cartItem.id),
              child: const Padding(
                padding: EdgeInsets.all(6),
                child: Icon(Icons.remove, color: Color(0xFF1B5E20), size: 18),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                cartItem.weightLabel,
                style: const TextStyle(
                  color: Color(0xFF1B5E20),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
            GestureDetector(
              onTap: () => ref.read(cartProvider.notifier).increaseQuantity(cartItem.id),
              child: const Padding(
                padding: EdgeInsets.all(6),
                child: Icon(Icons.add, color: Color(0xFF1B5E20), size: 18),
              ),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        ref.read(cartProvider.notifier).addItem(
          CartItem(
            id: name,
            name: name,
            price: actualPricePerKg * minOrderQty,
            originalPrice: null, // Removed hardcoded savings for now
            imageUrl: imageUrl,
            perKg: '₹${_formatExactPrice(actualPricePerKg)}/kg',
            unitWeight: minOrderQty,
            quantity: 1,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Icon(Icons.add, color: Color(0xFF1B5E20), size: 24),
      ),
    );
  }

  Widget _buildProductCard(String name, double actualPricePerKg, int minOrderQty, String imageUrl, {String? bulkInfo, String? savings}) {
    String priceStr = '₹${_formatExactPrice(actualPricePerKg * minOrderQty)} / ${minOrderQty}kg';
    String perKgStr = '₹${_formatExactPrice(actualPricePerKg)}/kg';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Container(
                height: 180,
                width: double.infinity,
                color: const Color(0xFFF8F9FA),
                child: Builder(builder: (context) {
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
                }),
              ),
            ),
            Positioned(
              bottom: 12,
              right: 12,
              child: _buildCartButton(name, actualPricePerKg, minOrderQty, imageUrl),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                style: const TextStyle(color: Colors.black, fontSize: 14),
                children: [
                  TextSpan(text: priceStr, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                  const TextSpan(text: ' (min)', style: TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              perKgStr,
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 6),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87),
            ),
            if (bulkInfo != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Text(
                  bulkInfo,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black87),
                ),
              ),
            ],
            if (savings != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.bolt, color: Colors.green, size: 16),
                  const SizedBox(width: 2),
                  Text(
                    savings,
                    style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ],
              ),
            ],
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _bottomNavIndex == 1
          ? CartScreen(
              onBrowseVegetables: () {
                setState(() {
                  _bottomNavIndex = 0;
                });
              },
              onNavigateToOrders: () {
                setState(() {
                  _bottomNavIndex = 0;
                });
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MyOrdersScreen(),
                  ),
                );
              },
            )
          : _bottomNavIndex == 2
              ? ReorderScreen(
                  onNavigateToCart: () {
                    setState(() {
                      _bottomNavIndex = 1;
                    });
                  },
                )
              : _bottomNavIndex == 3
                  ? ProfileScreen(
                      onNavigateToOrders: () {
                        setState(() {
                          _bottomNavIndex = 2;
                        });
                      },
                    )
                  : Stack(
                  children: [
                    RefreshIndicator(
                      onRefresh: () async {
                        ref.invalidate(categoriesProvider);
                        ref.invalidate(productsProvider);
                        ref.invalidate(activeOrderProvider);
                        try {
                          await Future.wait([
                            ref.read(categoriesProvider.future),
                            ref.read(productsProvider.future),
                            ref.read(activeOrderProvider.future),
                          ]);
                        } catch (_) {}
                      },
                      color: const Color(0xFF1E5622),
                      child: CustomScrollView(
            slivers: [
              // 1. Fixed Address & Tabs Section
              // 1. Scrolling Address Section
              SliverToBoxAdapter(
                child: Container(
                  color: const Color(0xFF1E5622),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10, bottom: 0),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.location_on, color: Colors.white, size: 28),
                                    const SizedBox(width: 10),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              ref.watch(authProvider).customer?.city ?? 'Location',
                                              style: TextStyle(
                                                color: Colors.white.withOpacity(0.9),
                                                fontSize: 22,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            const Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 24),
                                          ],
                                        ),
                                        Text(
                                          ref.watch(authProvider).customer?.addressLine1 ?? 'Select your address',
                                          style: const TextStyle(color: Colors.white70, fontSize: 14),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    _buildCircleIcon(Icons.notifications),
                                    const SizedBox(width: 12),
                                    _buildCoinBadge(),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // 2. Pinned Tabs Section (Respects Status Bar)
              SliverAppBar(
                pinned: true,
                primary: true,
                elevation: 0,
                backgroundColor: const Color(0xFF1E5622),
                toolbarHeight: 48,
                automaticallyImplyLeading: false,
                centerTitle: true,
                titleSpacing: 0,
                title: Row(
                  children: [
                    Expanded(child: _buildTab('Vegetables', 0)),
                    Expanded(child: _buildTab('Groceries', 1)),
                  ],
                ),
              ),

              if (_selectedTabIndex == 0) ...[
                // 2. Sticky Search Bar
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _StickyHeaderDelegate(
                    height: 90,
                    child: Container(
                      color: const Color(0xFF2E7D32),
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 15),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 56,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F3F4),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: TextField(
                                controller: _searchController,
                                onChanged: (value) {
                                  setState(() {
                                    _searchQuery = value;
                                    if (value.isNotEmpty) {
                                      final productsList = ref.read(productsProvider).value;
                                      if (productsList != null) {
                                        final matches = productsList.where((p) => p.name.toLowerCase().contains(value.toLowerCase())).toList();
                                        if (matches.isNotEmpty) {
                                          final firstMatch = matches.first;
                                          if (firstMatch.categories != null && firstMatch.categories!.isNotEmpty) {
                                            String? foundCat;
                                            for(var c in firstMatch.categories!) {
                                              if (c['category_name'] != null && c['category_name'] != 'All Vegetables') {
                                                foundCat = c['category_name'];
                                                break;
                                              }
                                            }
                                            _selectedCategory = foundCat ?? firstMatch.categories!.first['category_name'] ?? 'All Vegetables';
                                          } else {
                                            _selectedCategory = 'All Vegetables';
                                          }
                                        }
                                      }
                                    }
                                  });
                                },
                                decoration: InputDecoration(
                                  hintText: 'Carrot..',
                                  hintStyle: const TextStyle(color: Colors.grey, fontSize: 18),
                                  prefixIcon: const Icon(Icons.search, color: Colors.grey, size: 28),
                                  suffixIcon: _searchQuery.isNotEmpty
                                      ? IconButton(
                                          icon: const Icon(Icons.close, color: Colors.grey),
                                          onPressed: () {
                                            _searchController.clear();
                                            setState(() {
                                              _searchQuery = '';
                                            });
                                          },
                                        )
                                      : null,
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            height: 56,
                            width: 80,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset('assets/images/offer_chip.png', fit: BoxFit.contain),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // 3. Scrolling Promo Banner
                SliverToBoxAdapter(
                  child: Container(
                    color: const Color(0xFF2E7D32),
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset(
                        'assets/images/promo_banner.png',
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),

                // 4. Sticky Categories Row
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _StickyHeaderDelegate(
                    height: 140,
                    child: Container(
                      color: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: ref.watch(categoriesProvider).when(
                        data: (categories) {
                          return ListView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            children: [
                              _buildCategoryItem('All\nVegetables', 'assets/images/all_vegetables.png'),
                              ...categories.map<Widget>((cat) {
                                return _buildCategoryItem(
                                  cat['category_name'].replaceAll(' ', '\n'), 
                                  cat['category_image'] ?? 'assets/images/all_vegetables.png',
                                );
                              }),
                            ],
                          );
                        },
                        loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF1B5E20))),
                        error: (error, stack) => Center(child: Text('Error: $error')),
                      ),
                    ),
                  ),
                ),

                // 5. Product Grid
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: ref.watch(productsProvider).when(
                    data: (products) {
                      var filteredProducts = products;
                      if (_searchQuery.isNotEmpty) {
                        filteredProducts = filteredProducts.where((p) => p.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
                      } else {
                        filteredProducts = _selectedCategory == 'All Vegetables'
                            ? products
                            : products.where((p) {
                                if (p.categories == null) return false;
                                return p.categories!.any((cat) => cat['category_name'] == _selectedCategory);
                              }).toList();
                      }

                      if (filteredProducts.isEmpty) {
                        return const SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.all(40.0),
                            child: Center(
                              child: Text('No products found in this category.', style: TextStyle(color: Colors.black54, fontSize: 16)),
                            ),
                          ),
                        );
                      }

                      final rows = <Widget>[];
                      for (int i = 0; i < filteredProducts.length; i += 2) {
                        rows.add(
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _buildProductCard(
                                  filteredProducts[i].name,
                                  filteredProducts[i].price,
                                  filteredProducts[i].minOrderQty,
                                  filteredProducts[i].imageUrl ?? 'assets/images/all_vegetables.png',
                                ),
                              ),
                              const SizedBox(width: 20),
                              if (i + 1 < filteredProducts.length)
                                Expanded(
                                  child: _buildProductCard(
                                    filteredProducts[i + 1].name,
                                    filteredProducts[i + 1].price,
                                    filteredProducts[i + 1].minOrderQty,
                                    filteredProducts[i + 1].imageUrl ?? 'assets/images/all_vegetables.png',
                                  ),
                                )
                              else
                                const Spacer(),
                            ],
                          )
                        );
                        rows.add(const SizedBox(height: 32));
                      }

                      return SliverList(
                        delegate: SliverChildListDelegate([
                          const SizedBox(height: 20),
                          ...rows,
                        ]),
                      );
                    },
                    loading: () => const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(40.0),
                        child: Center(child: CircularProgressIndicator(color: Color(0xFF1B5E20))),
                      ),
                    ),
                    error: (e, st) => SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Center(child: Text('Error: $e')),
                      ),
                    ),
                  ),
                ),
              ] else ...[
                // Groceries Tab Content
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/grocery_cart.png',
                          height: 280,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 30),
                        const Text(
                          'Fresh groceries coming soon!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 22,
                            color: Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Bringing you more than just vegetables, very soon!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.black45,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          ),
        ),
        // Floating Status Bar
          if (_selectedTabIndex == 0)
            ref.watch(activeOrderProvider).when(
              data: (activeOrder) {
                if (activeOrder == null) return const SizedBox();

                String displayStatus = 'Processing';
                String displaySubtext = 'Preparing your order';
                
                if (activeOrder['status'] == 'Packed') {
                  displayStatus = 'Ready for dispatch';
                  displaySubtext = 'Fast delivery ahead 🚚';
                } else if (activeOrder['status'] == 'Dispatched') {
                  displayStatus = 'Out for delivery';
                  displaySubtext = 'Arriving soon 🚚';
                } else if (activeOrder['status'] == 'Pending') {
                  displayStatus = 'Order Placed';
                  displaySubtext = 'Waiting for approval';
                } else if (activeOrder['status'] == 'Approved') {
                  displayStatus = 'Order Approved';
                  displaySubtext = 'Processing your order';
                }

                return Positioned(
                  bottom: 30,
                  left: 20,
                  right: 20,
                  child: GestureDetector(
                    onTap: () {
                      final DateTime dt = DateTime.parse(activeOrder['order_placed_at']);
                      final String dateStr = DateFormat('MMM d, yyyy • h:mm a').format(dt);
                      
                      final List<Map<String, dynamic>> formattedItems = (activeOrder['items'] as List).map((item) {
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

                      String shortId = activeOrder['id'].toString();
                      if (shortId.contains('-')) {
                        shortId = shortId.split('-')[0].toUpperCase();
                      }

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => OrderDetailScreen(
                            orderId: shortId,
                            dateStr: dateStr,
                            itemTotal: (activeOrder['initial_total'] as num).toDouble(),
                            deliveryCharge: 0.0,
                            savings: 0.0,
                            totalPaid: (activeOrder['grand_total_due'] as num).toDouble() > 0 ? (activeOrder['grand_total_due'] as num).toDouble() : (activeOrder['initial_total'] as num).toDouble(),
                            isDelivered: false,
                            items: formattedItems,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1B5E20),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayStatus,
                                style: const TextStyle(color: Colors.white70, fontSize: 12),
                              ),
                              Text(
                                displaySubtext,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                            ],
                          ),
                          const Spacer(),
                          const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 20),
                        ],
                      ),
                    ),
                  ),
                );
              },
              loading: () => const SizedBox(),
              error: (_, __) => const SizedBox(),
            ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.only(top: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _bottomNavIndex,
          onTap: (index) {
            setState(() {
              _bottomNavIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          selectedItemColor: const Color(0xFF1B5E20),
          unselectedItemColor: Colors.grey[400],
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          unselectedLabelStyle: const TextStyle(fontSize: 12),
          showUnselectedLabels: true,
          items: [
            const BottomNavigationBarItem(icon: Icon(Icons.home_rounded, size: 30), label: 'Home'),
            BottomNavigationBarItem(
              icon: Badge(
                isLabelVisible: ref.watch(cartProvider).isNotEmpty,
                label: Text('${ref.watch(cartProvider).length}'),
                backgroundColor: const Color(0xFFD84315),
                child: const Icon(Icons.shopping_cart_outlined, size: 30),
              ),
              label: 'Cart',
            ),
            const BottomNavigationBarItem(icon: Icon(Icons.sync_rounded, size: 30), label: 'Reorder'),
            const BottomNavigationBarItem(icon: Icon(Icons.person_outline_rounded, size: 30), label: 'Profile'),
          ],
        ),
      ),
    );
  }

  Widget _buildTab(String title, int index) {
    bool isSelected = _selectedTabIndex == index;
    Color tabColor = Colors.transparent;
    Color textColor = Colors.white;

    if (isSelected) {
      if (index == 0) {
        tabColor = const Color(0xFF2E7D32);
        textColor = Colors.white;
      } else {
        tabColor = Colors.white;
        textColor = const Color(0xFF1B5E20);
      }
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTabIndex = index;
        });
      },
      child: CustomPaint(
        painter: isSelected ? TabPainter(color: tabColor) : null,
        child: Container(
          width: double.infinity,
          alignment: Alignment.center,
          padding: const EdgeInsets.fromLTRB(0, 14, 0, 10),
          child: Text(
            title,
            style: TextStyle(
              color: textColor,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              fontSize: 20,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryItem(String title, String imageUrl, {Widget? trailing}) {
    bool isSelected = _selectedCategory == title.replaceAll('\n', ' ');
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategory = title.replaceAll('\n', ' ');
        });
      },
      child: Padding(
        padding: const EdgeInsets.only(right: 24),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFE8F5E9) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? const Color(0xFF1B5E20) : Colors.transparent,
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Builder(builder: (context) {
                  if (imageUrl.isEmpty) {
                    return Image.asset('assets/images/all_vegetables.png', height: 64, width: 64, fit: BoxFit.cover);
                  } else if (imageUrl.startsWith('assets/')) {
                    return Image.asset(imageUrl, height: 64, width: 64, fit: BoxFit.cover, errorBuilder: (c, e, s) => Image.asset('assets/images/all_vegetables.png', height: 64, width: 64, fit: BoxFit.cover));
                  } else if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
                    return Image.network(imageUrl, height: 64, width: 64, fit: BoxFit.cover, errorBuilder: (c, e, s) => Image.asset('assets/images/all_vegetables.png', height: 64, width: 64, fit: BoxFit.cover));
                  } else {
                    try {
                      var b64 = imageUrl.contains(',') ? imageUrl.split(',').last : imageUrl;
                      b64 = b64.replaceAll('-', '+').replaceAll('_', '/').replaceAll(RegExp(r'[^A-Za-z0-9+/=]'), '');
                      int padLength = (4 - b64.length % 4) % 4;
                      b64 = b64.padRight(b64.length + padLength, '=');
                      if (b64.isEmpty) return Image.asset('assets/images/all_vegetables.png', height: 64, width: 64, fit: BoxFit.cover);
                      return Image.memory(base64Decode(b64), height: 64, width: 64, fit: BoxFit.cover, errorBuilder: (c, e, s) => Image.asset('assets/images/all_vegetables.png', height: 64, width: 64, fit: BoxFit.cover));
                    } catch (e) {
                      return Image.asset('assets/images/all_vegetables.png', height: 64, width: 64, fit: BoxFit.cover);
                    }
                  }
                }),
              ),
            ),
            const SizedBox(height: 10),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: title),
                  if (trailing != null) ...[
                    const WidgetSpan(child: SizedBox(width: 4)),
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: trailing,
                    ),
                  ],
                ],
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? const Color(0xFF1B5E20) : Colors.black54,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCircleIcon(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF1D6222).withOpacity(0.4),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Colors.white, size: 26),
    );
  }

  Widget _buildCoinBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1D6222).withOpacity(0.4),
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Row(
        children: [
          Icon(Icons.monetization_on, color: Color(0xFFFFD700), size: 24),
          SizedBox(width: 8),
          Text(
            '0',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double height;

  _StickyHeaderDelegate({required this.child, required this.height});

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return SizedBox.expand(child: child);
  }

  @override
  double get maxExtent => height;

  @override
  double get minExtent => height;

  @override
  bool shouldRebuild(covariant _StickyHeaderDelegate oldDelegate) {
    return oldDelegate.child != child || oldDelegate.height != height;
  }
}

class TabPainter extends CustomPainter {
  final Color color;
  TabPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path();
    const double radius = 16;
    const double flareRadius = 12;

    path.moveTo(-flareRadius, size.height);
    path.quadraticBezierTo(0, size.height, 0, size.height - flareRadius);
    path.lineTo(0, radius);
    path.quadraticBezierTo(0, 0, radius, 0);
    path.lineTo(size.width - radius, 0);
    path.quadraticBezierTo(size.width, 0, size.width, radius);
    path.lineTo(size.width, size.height - flareRadius);
    path.quadraticBezierTo(size.width, size.height, size.width + flareRadius, size.height);
    path.lineTo(-flareRadius, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
