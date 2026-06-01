import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import '../../providers/profile_provider.dart';
import '../../services/api_service.dart';
import '../auth/approval_pending_screen.dart';

class ShopDetailsScreen extends ConsumerStatefulWidget {
  const ShopDetailsScreen({super.key});

  @override
  ConsumerState<ShopDetailsScreen> createState() => _ShopDetailsScreenState();
}

class _ShopDetailsScreenState extends ConsumerState<ShopDetailsScreen> {
  late final TextEditingController _shopNameController;
  late final TextEditingController _shopLocationController;
  String _selectedCategory = 'Super Mart 🏢';
  bool _isLoading = true;
  bool _isEditingEnabled = false;
  bool _isSaving = false;
  String _initialShopName = '';
  String _initialAddress = '';
  String _initialCategory = 'Super Mart 🏢';
  String _shopImage = '';

  @override
  void initState() {
    super.initState();
    _shopNameController = TextEditingController();
    _shopLocationController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProfileData();
    });
  }

  Future<void> _loadProfileData() async {
    try {
      final profile = await ref.read(customerProfileProvider.future);
      
      if (!mounted) return;
      setState(() {
        _initialShopName = profile['business_name'] ?? '';
        _shopNameController.text = _initialShopName;
        _shopImage = profile['shop_image'] ?? '';
        
        final String address1 = profile['address_line1']?.toString() ?? '';
        final String city = profile['city']?.toString() ?? '';
        final String state = profile['state']?.toString() ?? '';
        final String zip = profile['postal_code']?.toString() ?? '';
        
        List<String> parts = <String>[address1, city, state, zip].where((p) => p.isNotEmpty).toList();
        _initialAddress = parts.join(', ');
        
        _shopLocationController.text = _initialAddress;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _shopNameController.dispose();
    _shopLocationController.dispose();
    super.dispose();
  }

  void _requestEditPermission() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Color(0xFFD84315), size: 28),
              SizedBox(width: 12),
              Text(
                'Edit Shop Details',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: const Text(
            'Are you sure you want to edit your shop details? Any changes made here will require re-approval from the admin, and you will be logged out until approved.',
            style: TextStyle(
              fontSize: 15,
              height: 1.4,
              color: Colors.black87,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  _isEditingEnabled = true;
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD84315), // Deep warning red-orange
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Enable Editing',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _saveChanges() async {
    final bool hasChanges = _shopNameController.text.trim() != _initialShopName ||
        _shopLocationController.text.trim() != _initialAddress ||
        _selectedCategory != _initialCategory;

    if (!hasChanges) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.info_outline_rounded, color: Colors.white),
              SizedBox(width: 12),
              Text(
                'No changes were made.',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          backgroundColor: Colors.black87,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      Navigator.pop(context);
      return;
    }

    setState(() => _isSaving = true);
    
    try {
      final apiService = ref.read(apiServiceProvider);
      await apiService.updateCustomerProfile({
        'business_name': _shopNameController.text.trim(),
        'address_line1': _shopLocationController.text.trim(),
        // To simplify, we save the entire address string to address_line1 for now
      });

      if (!mounted) return;
      
      // Show changes sent feedback SnackBar
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Colors.white),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Shop details submitted! Logging out...',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF1B5E20),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );

      // Push ApprovalPendingScreen and clear entire stack (logging out of app dashboard)
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const ApprovalPendingScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update: $e'), backgroundColor: Colors.red),
      );
      setState(() => _isSaving = false);
    }
  }

  Widget _buildImage(String imageUrl) {
    if (imageUrl.isEmpty) {
      return Image.asset('assets/images/shop_1.png', fit: BoxFit.cover);
    } else if (imageUrl.startsWith('assets/')) {
      return Image.asset(imageUrl, fit: BoxFit.cover, errorBuilder: (c, e, s) => Image.asset('assets/images/shop_1.png', fit: BoxFit.cover));
    } else if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      return Image.network(imageUrl, fit: BoxFit.cover, errorBuilder: (c, e, s) => Image.asset('assets/images/shop_1.png', fit: BoxFit.cover));
    } else {
      try {
        var b64 = imageUrl.contains(',') ? imageUrl.split(',').last : imageUrl;
        b64 = b64.replaceAll('-', '+').replaceAll('_', '/').replaceAll(RegExp(r'[^A-Za-z0-9+/=]'), '');
        int padLength = (4 - b64.length % 4) % 4;
        b64 = b64.padRight(b64.length + padLength, '=');
        if (b64.isEmpty) return Image.asset('assets/images/shop_1.png', fit: BoxFit.cover);
        return Image.memory(base64Decode(b64), fit: BoxFit.cover, errorBuilder: (c, e, s) => Image.asset('assets/images/shop_1.png', fit: BoxFit.cover));
      } catch (e) {
        return Image.asset('assets/images/shop_1.png', fit: BoxFit.cover);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Shop Details',
          style: TextStyle(
            color: Colors.black,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
        actions: [
          if (!_isEditingEnabled && !_isLoading)
            IconButton(
              icon: const Icon(Icons.edit_rounded, color: Colors.black87),
              onPressed: _requestEditPermission,
              tooltip: 'Edit Shop Details',
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF1B5E20)))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Shop Name Field
            const Text(
              'Shop Name',
              style: TextStyle(
                fontSize: 15,
                color: Colors.black54,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _shopNameController,
              readOnly: !_isEditingEnabled,
              decoration: InputDecoration(
                filled: true,
                fillColor: _isEditingEnabled ? const Color(0xFFF1F3F4) : const Color(0xFFE8EAED),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              ),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _isEditingEnabled ? Colors.black87 : Colors.black54,
              ),
            ),
            const SizedBox(height: 24),

            // Shop Location Field
            const Text(
              'Shop Location',
              style: TextStyle(
                fontSize: 15,
                color: Colors.black54,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _shopLocationController,
              readOnly: !_isEditingEnabled,
              decoration: InputDecoration(
                filled: true,
                fillColor: _isEditingEnabled ? const Color(0xFFF1F3F4) : const Color(0xFFE8EAED),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              ),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _isEditingEnabled ? Colors.black87 : Colors.black54,
              ),
            ),
            const SizedBox(height: 24),

            // Shop Photo Header
            const Text(
              'Shop Photo',
              style: TextStyle(
                fontSize: 15,
                color: Colors.black54,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    width: 140,
                    height: 100,
                    child: _buildImage(_shopImage),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Business Category Header
            const Text(
              'Business Category',
              style: TextStyle(
                fontSize: 15,
                color: Colors.black54,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _buildCategoryChip('Wholesaler 📦'),
                _buildCategoryChip('Super Mart 🏢'),
                _buildCategoryChip('Retailer 🏪'),
              ],
            ),
            const SizedBox(height: 24),

            // Disclaimer Panel
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E1), // Soft warning amber
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFFFE082), width: 1),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Color(0xFFFF8F00), // Rich gold/orange
                    size: 22,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Any changes made to the shop details need to be re-approved by the admin which might take 1-2 working days.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.black87,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (!_isEditingEnabled)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  'Tap the edit icon at the top right to enable editing.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: _isEditingEnabled
            ? Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _saveChanges,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B5E20),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: _isSaving
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : const Text(
                      'Save Changes',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ) : const SizedBox(),
      ),
    );
  }

  Widget _buildCategoryChip(String title) {
    bool isSelected = _selectedCategory == title;
    return GestureDetector(
      onTap: () {
        if (!_isEditingEnabled) return;
        setState(() {
          _selectedCategory = title;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE8F5E9) : const Color(0xFFF1F3F4),
          borderRadius: BorderRadius.circular(12),
          border: isSelected
              ? Border.all(color: const Color(0xFF1B5E20), width: 1.2)
              : Border.all(color: Colors.transparent),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            color: isSelected ? const Color(0xFF1B5E20) : Colors.black87,
          ),
        ),
      ),
    );
  }
}
