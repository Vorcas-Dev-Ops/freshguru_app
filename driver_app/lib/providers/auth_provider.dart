import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import '../models/driver.dart';

final apiServiceProvider = Provider((ref) => ApiService());

class AuthState {
  final Driver? driver;
  final bool isLoading;
  final String? error;

  AuthState({this.driver, this.isLoading = false, this.error});

  AuthState copyWith({Driver? driver, bool? isLoading, String? error}) {
    return AuthState(
      driver: driver ?? this.driver,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    return AuthState();
  }

  Future<void> checkDriver(String mobile) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final apiService = ref.read(apiServiceProvider);
      await apiService.checkDriver(mobile);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString().replaceAll('Exception: ', ''), isLoading: false);
      rethrow;
    }
  }

  Future<void> login(String mobile, String otp) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final apiService = ref.read(apiServiceProvider);
      final data = await apiService.loginDriver(mobile, otp);
      state = state.copyWith(driver: Driver.fromJson(data), isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> logout() async {
    final apiService = ref.read(apiServiceProvider);
    await apiService.clearAuth();
    state = AuthState();
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
