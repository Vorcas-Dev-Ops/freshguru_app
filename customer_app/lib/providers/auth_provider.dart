import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import '../models/customer.dart';

class AuthState {
  final Customer? customer;
  final bool isLoading;
  final bool isInitialized;
  final bool isCacheLoaded;
  final String? error;

  AuthState({
    this.customer,
    this.isLoading = false,
    this.isInitialized = false,
    this.isCacheLoaded = false,
    this.error,
  });

  AuthState copyWith({
    Customer? customer,
    bool? isLoading,
    bool? isInitialized,
    bool? isCacheLoaded,
    String? error,
  }) {
    return AuthState(
      customer: customer ?? this.customer,
      isLoading: isLoading ?? this.isLoading,
      isInitialized: isInitialized ?? this.isInitialized,
      isCacheLoaded: isCacheLoaded ?? this.isCacheLoaded,
      error: error,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    // Start auth check and load cache as soon as provider is initialized
    _initAuth();
    return AuthState();
  }

  Future<void> _initAuth() async {
    // 1. Try to load from cache immediately for instant UI
    try {
      final apiService = ref.read(apiServiceProvider);
      final cachedProfile = await apiService.getCachedCustomerProfile();
      if (cachedProfile != null) {
        state = state.copyWith(
          customer: Customer.fromJson(cachedProfile),
          isCacheLoaded: true,
        );
      } else {
        state = state.copyWith(isCacheLoaded: true);
      }
    } catch (e) {
      print('Error loading cached profile: $e');
      state = state.copyWith(isCacheLoaded: true);
    }

    // 2. Perform live network check
    await checkAuth();
  }

  Future<void> checkAuth() async {
    try {
      final apiService = ref.read(apiServiceProvider);
      final token = await apiService.getToken();
      
      if (token != null) {
        final profile = await apiService.getCustomerProfile();
        final customer = Customer.fromJson(profile);
        
        // Save to cache for next time
        await apiService.saveCustomerProfileLocally(profile);
        
        print('DEBUG: AuthNotifier checkAuth - Fetched Customer: ${customer.name}, ${customer.email}');
        state = state.copyWith(
          customer: customer,
          isInitialized: true,
        );
      } else {
        state = state.copyWith(isInitialized: true);
      }
    } catch (e) {
      // If profile fails, could be invalid token, clear it ONLY if it's an auth error
      // For now, let's just mark initialized so Splash can progress
      state = state.copyWith(isInitialized: true);
    }
  }

  void updateCustomer(Customer updatedCustomer) {
    state = state.copyWith(customer: updatedCustomer);
  }

  Future<void> login(String mobile, String otp) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final apiService = ref.read(apiServiceProvider);
      final data = await apiService.loginCustomer(mobile, otp);
      final listData = data; // Backend returns the full profile now
      
      // Save to cache
      await apiService.saveCustomerProfileLocally(listData);
      
      state = state.copyWith(customer: Customer.fromJson(listData), isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> logout() async {
    final apiService = ref.read(apiServiceProvider);
    await apiService.clearAuth();
    state = AuthState(isInitialized: true);
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
