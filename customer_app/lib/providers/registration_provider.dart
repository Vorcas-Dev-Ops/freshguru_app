import 'dart:io';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import 'auth_provider.dart';

class RegistrationState {
  final String? name;
  final String? email;
  final String? referralCode;
  final String? shopLocation;
  final String? category;
  final String? shopName;
  final List<File>? shopImages;
  final bool isSubmitting;
  final String? error;

  RegistrationState({
    this.name,
    this.email,
    this.referralCode,
    this.shopLocation,
    this.category,
    this.shopName,
    this.shopImages,
    this.isSubmitting = false,
    this.error,
  });

  RegistrationState copyWith({
    String? name,
    String? email,
    String? referralCode,
    String? shopLocation,
    String? category,
    String? shopName,
    List<File>? shopImages,
    bool? isSubmitting,
    String? error,
  }) {
    return RegistrationState(
      name: name ?? this.name,
      email: email ?? this.email,
      referralCode: referralCode ?? this.referralCode,
      shopLocation: shopLocation ?? this.shopLocation,
      category: category ?? this.category,
      shopName: shopName ?? this.shopName,
      shopImages: shopImages ?? this.shopImages,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: error ?? this.error,
    );
  }
}

class RegistrationNotifier extends Notifier<RegistrationState> {
  @override
  RegistrationState build() {
    return RegistrationState();
  }

  Future<void> updatePersonalDetails({required String name, required String email, String? referral}) async {
    state = state.copyWith(name: name, email: email, referralCode: referral);
    
    // Save to backend immediately
    try {
      final apiService = ref.read(apiServiceProvider);
      await apiService.updateCustomerProfile({
        'name': name,
        'email': email,
        'referral_code': referral,
      });

      // Update auth state so app knows we have these details
      final authNotifier = ref.read(authProvider.notifier);
      final currentAuth = ref.read(authProvider).customer;
      if (currentAuth != null) {
        final updatedCustomer = currentAuth.copyWith(
          name: name,
          email: email,
          referralCode: referral,
        );
        // Force state update and cache update
        authNotifier.updateCustomer(updatedCustomer);
        await apiService.saveCustomerProfileLocally(updatedCustomer.toJson());
      }
    } catch (e) {
      print('Error saving personal details: $e');
    }
  }

  Future<void> updateBusinessDetails({
    String? location, // kept for backward compatibility if needed, else optional
    required String addressLine1,
    required String city,
    required String state,
    required String postalCode,
    required String category,
    required String shopName,
    List<File>? shopImages,
  }) async {
    this.state = this.state.copyWith(
      shopLocation: location,
      category: category, 
      shopName: shopName, 
      shopImages: shopImages
    );

    // Save to backend immediately
    try {
      final apiService = ref.read(apiServiceProvider);

      // Convert first image to base64 if available
      String? shopImageBase64;
      if (shopImages != null && shopImages.isNotEmpty) {
        final bytes = await shopImages[0].readAsBytes();
        shopImageBase64 = base64Encode(bytes);
      }

      final payload = {
        'business_name': shopName,
        'category': category,
        'address_line1': addressLine1,
        'city': city,
        'state': state,
        'postal_code': postalCode,
        if (shopImageBase64 != null) 'shop_image': shopImageBase64,
      };

      await apiService.updateCustomerProfile(payload);

      // Update auth state so app knows we have these details locally
      final authNotifier = ref.read(authProvider.notifier);
      final currentAuth = ref.read(authProvider).customer;
      if (currentAuth != null) {
        final updatedCustomer = currentAuth.copyWith(
          businessName: shopName,
          category: category,
          addressLine1: addressLine1,
          city: city,
          state: state,
          postalCode: postalCode,
          // shopImage is not stored locally in base64 to save memory, 
          // backend will return full URL on next fetch.
        );
        // Force state update and cache update
        authNotifier.updateCustomer(updatedCustomer);
        await apiService.saveCustomerProfileLocally(updatedCustomer.toJson());
      }

    } catch (e) {
      print('Error saving business details: $e');
    }
  }

  Future<bool> submitRegistration() async {
    state = state.copyWith(isSubmitting: true, error: null);
    try {
      // Data is already saved step-by-step
      await Future.delayed(const Duration(seconds: 1)); // UX feel
      state = state.copyWith(isSubmitting: false);
      return true;
    } catch (e) {
      state = state.copyWith(isSubmitting: false, error: e.toString());
      return false;
    }
  }
}

final registrationProvider = NotifierProvider<RegistrationNotifier, RegistrationState>(RegistrationNotifier.new);
