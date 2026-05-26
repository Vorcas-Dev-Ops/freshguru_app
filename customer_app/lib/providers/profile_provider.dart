import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';

final customerProfileProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final apiService = ref.watch(apiServiceProvider);
  
  // Check cache first for immediate UI
  final cached = await apiService.getCachedCustomerProfile();
  
  try {
    // Fetch fresh data from network
    final profile = await apiService.getCustomerProfile();
    // Save to cache
    await apiService.saveCustomerProfileLocally(profile);
    return profile;
  } catch (e) {
    if (cached != null) {
      return cached; // Return cache if network fails
    }
    rethrow;
  }
});
