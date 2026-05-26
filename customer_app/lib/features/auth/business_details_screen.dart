import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../../core/widgets/registration_stepper.dart';
import '../../providers/registration_provider.dart';
import '../../providers/auth_provider.dart';

class BusinessDetailsScreen extends ConsumerStatefulWidget {
  const BusinessDetailsScreen({super.key});

  @override
  ConsumerState<BusinessDetailsScreen> createState() => _BusinessDetailsScreenState();
}

class _BusinessDetailsScreenState extends ConsumerState<BusinessDetailsScreen> {
  String _selectedCategory = 'Super Mart';
  final _locationController = TextEditingController();
  final _shopNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final List<File> _shopImages = [];
  final ImagePicker _picker = ImagePicker();

  bool get _isValid {
    return _addressController.text.trim().isNotEmpty && 
           _cityController.text.trim().isNotEmpty &&
           _stateController.text.trim().isNotEmpty &&
           _postalCodeController.text.trim().isNotEmpty &&
           _shopNameController.text.trim().isNotEmpty &&
           _selectedCategory.isNotEmpty;
  }

  @override
  void initState() {
    super.initState();
    _locationController.addListener(() => setState(() {}));
    _shopNameController.addListener(() => setState(() {}));
    _addressController.addListener(() => setState(() {}));
    _cityController.addListener(() => setState(() {}));
    _stateController.addListener(() => setState(() {}));
    _postalCodeController.addListener(() => setState(() {}));

    // Initial pre-fill
    Future.microtask(() {
      final customer = ref.read(authProvider).customer;
      if (customer != null) _populateFields(customer);
    });
  }

  void _populateFields(customer) {
    if (_shopNameController.text.isEmpty && customer.businessName != null) {
      _shopNameController.text = customer.businessName!;
    }
    if (customer.category != null) {
      _selectedCategory = customer.category!;
    }
    if (_addressController.text.isEmpty && customer.addressLine1 != null && customer.addressLine1 != 'Primary Address') {
      _addressController.text = customer.addressLine1!;
    }
    if (_cityController.text.isEmpty && customer.city != null && customer.city != 'Default City') {
      _cityController.text = customer.city!;
    }
    if (_stateController.text.isEmpty && customer.state != null && customer.state != 'Default State') {
      _stateController.text = customer.state!;
    }
    if (_postalCodeController.text.isEmpty && customer.postalCode != null && customer.postalCode != '000000') {
      _postalCodeController.text = customer.postalCode!;
    }
    setState(() {});
  }

  @override
  void dispose() {
    _locationController.dispose();
    _shopNameController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _postalCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Listen for auth changes to populate fields when data arrives from backend (Race condition fix)
    ref.listen(authProvider, (previous, next) {
      if (next.customer != null) {
        _populateFields(next.customer!);
      }
    });

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: RegistrationStepper(currentStep: 3),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Business Details',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Tell us about you and your shop',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 32),
                    _buildLocationInput(),
                    const SizedBox(height: 32),
                    _buildShopPhotoSection(),
                    const SizedBox(height: 32),
                    _buildCategorySection(),
                    const SizedBox(height: 32),
                    _buildInputField('Shop Name *', _shopNameController, "Shop's Name"),
                  ],
                ),
              ),
            ),
            _buildBottomButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Shop Location *',
          style: TextStyle(fontSize: 14, color: Colors.black54),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _locationController,
          decoration: InputDecoration(
            hintText: 'Search Location',
            filled: true,
            fillColor: const Color(0xFFF3F4F6),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: () {
            _locationController.text = "Current GPS Location";
          },
          icon: const Icon(Icons.my_location, color: Color(0xFF158026), size: 18),
          label: const Text(
            'Use current location',
            style: TextStyle(color: Color(0xFF158026), fontWeight: FontWeight.w600),
          ),
          style: TextButton.styleFrom(padding: EdgeInsets.zero),
        ),
        const SizedBox(height: 16),
        _buildInputField('Address Line 1 *', _addressController, "Shop number, building, street"),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _buildInputField('City *', _cityController, "City")),
            const SizedBox(width: 16),
            Expanded(child: _buildInputField('State *', _stateController, "State")),
          ],
        ),
        const SizedBox(height: 16),
        _buildInputField('Postal Code *', _postalCodeController, "Zip/Postal Code"),
      ],
    );
  }

  Widget _buildShopPhotoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Shop Photo',
          style: TextStyle(fontSize: 14, color: Colors.black54),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            ...List.generate(_shopImages.length, (index) => Padding(
              padding: const EdgeInsets.only(right: 16),
              child: _buildPhotoBox(index),
            )),
            if (_shopImages.length < 2)
              _buildAddPhotoButton(),
          ],
        ),
      ],
    );
  }

  Widget _buildAddPhotoButton() {
    return GestureDetector(
      onTap: _showImageSourceDialog,
      child: Container(
        width: 140,
        height: 100,
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black12, style: BorderStyle.solid),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_a_photo, color: Color(0xFF158026), size: 30),
            SizedBox(height: 4),
            Text('Add Photo', style: TextStyle(color: Colors.black38, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoBox(int index) {
    return Stack(
      children: [
        Container(
          width: 140,
          height: 100,
          decoration: BoxDecoration(
            color: const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(12),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              _shopImages[index],
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned(
          top: 4,
          right: 4,
          child: GestureDetector(
            onTap: () => setState(() => _shopImages.removeAt(index)),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategorySection() {
    final categories = ['Retailer', 'Super Mart', 'Wholesaler', 'Vendor / Street seller'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Business Category *',
          style: TextStyle(fontSize: 14, color: Colors.black54),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: categories.map((cat) => _buildCategoryChip(cat)).toList(),
        ),
      ],
    );
  }

  Widget _buildCategoryChip(String category) {
    bool isSelected = _selectedCategory == category;
    return GestureDetector(
      onTap: () => setState(() => _selectedCategory = category),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.transparent : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(12),
          border: isSelected ? Border.all(color: const Color(0xFF158026)) : null,
        ),
        child: Text(
          category,
          style: TextStyle(
            color: isSelected ? const Color(0xFF158026) : Colors.black87,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: Colors.black54),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: const Color(0xFFF3F4F6),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomButtons() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(14),
            ),
            child: IconButton(
              icon: const Icon(Icons.chevron_left, color: Colors.black87),
              onPressed: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                } else {
                  final customer = ref.read(authProvider).customer;
                  if (customer != null) {
                    Navigator.pushReplacementNamed(context, '/personal_details', arguments: customer.mobileNumber);
                  }
                }
              },
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: _isValid ? () async {
                  await ref.read(registrationProvider.notifier).updateBusinessDetails(
                    location: _locationController.text,
                    addressLine1: _addressController.text,
                    city: _cityController.text,
                    state: _stateController.text,
                    postalCode: _postalCodeController.text,
                    category: _selectedCategory,
                    shopName: _shopNameController.text,
                    shopImages: _shopImages,
                  );
                  if (mounted) Navigator.pushNamed(context, '/approval_pending');
                } : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isValid ? const Color(0xFF158026) : Colors.grey[300],
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'Next',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: _isValid ? Colors.white : Colors.black26,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library, color: Color(0xFF158026)),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Color(0xFF158026)),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        setState(() {
          _shopImages.add(File(pickedFile.path));
        });
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }
}
