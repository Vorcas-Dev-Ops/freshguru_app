import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/widgets/registration_stepper.dart';
import '../../providers/registration_provider.dart';
import '../../providers/auth_provider.dart';

class PersonalDetailsScreen extends ConsumerStatefulWidget {
  final String mobileNumber;
  const PersonalDetailsScreen({super.key, required this.mobileNumber});

  @override
  ConsumerState<PersonalDetailsScreen> createState() => _PersonalDetailsScreenState();
}

class _PersonalDetailsScreenState extends ConsumerState<PersonalDetailsScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _referralController = TextEditingController();

  bool get _isValid {
    return _nameController.text.trim().isNotEmpty && 
           _emailController.text.trim().isNotEmpty &&
           _emailController.text.contains('@');
  }

  @override
  void initState() {
    super.initState();
    _nameController.addListener(() => setState(() {}));
    _emailController.addListener(() => setState(() {}));

    // Initial pre-fill if data is already available
    Future.microtask(() {
      final customer = ref.read(authProvider).customer;
      if (customer != null) {
        _populateFields(customer);
      }
    });
  }

  void _populateFields(customer) {
    if (_nameController.text.isEmpty && customer.name != null) {
      _nameController.text = customer.name!;
    }
    if (_emailController.text.isEmpty && customer.email != null) {
      _emailController.text = customer.email!;
    }
    if (_referralController.text.isEmpty && customer.referralCode != null) {
      _referralController.text = customer.referralCode!;
    }
    setState(() {});
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _referralController.dispose();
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
              child: RegistrationStepper(currentStep: 2),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Basic Details',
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
                    _buildInputField('Enter Name *', _nameController, 'Your Name'),
                    const SizedBox(height: 20),
                    _buildInputField('Enter Mobile Number', TextEditingController(text: widget.mobileNumber), widget.mobileNumber, readOnly: true),
                    const SizedBox(height: 20),
                    _buildInputField('Enter Email *', _emailController, 'Your Email', keyboardType: TextInputType.emailAddress),
                    const SizedBox(height: 20),
                    _buildInputField('Have a referral code? (Optional)', _referralController, 'Referral Code'),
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

  Widget _buildInputField(String label, TextEditingController controller, String hint, {bool readOnly = false, TextInputType? keyboardType}) {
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
          readOnly: readOnly,
          keyboardType: keyboardType,
          style: TextStyle(color: readOnly ? Colors.black38 : Colors.black87),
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
              onPressed: () => Navigator.pop(context),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: _isValid ? () async {
                  await ref.read(registrationProvider.notifier).updatePersonalDetails(
                    name: _nameController.text,
                    email: _emailController.text,
                    referral: _referralController.text,
                  );
                  if (mounted) Navigator.pushNamed(context, '/business_details');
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
}
