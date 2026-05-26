import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart_item.dart';

class CartNotifier extends Notifier<List<CartItem>> {
  @override
  List<CartItem> build() {
    return [];
  }

  void addItem(CartItem item) {
    final existingIndex = state.indexWhere((element) => element.id == item.id);
    if (existingIndex >= 0) {
      final existingItem = state[existingIndex];
      state = [
        ...state.sublist(0, existingIndex),
        existingItem.copyWith(quantity: existingItem.quantity + 1),
        ...state.sublist(existingIndex + 1),
      ];
    } else {
      state = [...state, item];
    }
  }

  void removeItem(String id) {
    state = state.where((element) => element.id != id).toList();
  }

  void increaseQuantity(String id) {
    final index = state.indexWhere((element) => element.id == id);
    if (index >= 0) {
      final item = state[index];
      state = [
        ...state.sublist(0, index),
        item.copyWith(quantity: item.quantity + 1),
        ...state.sublist(index + 1),
      ];
    }
  }

  void decreaseQuantity(String id) {
    final index = state.indexWhere((element) => element.id == id);
    if (index >= 0) {
      final item = state[index];
      if (item.quantity <= 1) {
        removeItem(id);
      } else {
        state = [
          ...state.sublist(0, index),
          item.copyWith(quantity: item.quantity - 1),
          ...state.sublist(index + 1),
        ];
      }
    }
  }

  void updateQuantity(String id, int quantity) {
    if (quantity <= 0) {
      removeItem(id);
      return;
    }
    final index = state.indexWhere((element) => element.id == id);
    if (index >= 0) {
      final item = state[index];
      state = [
        ...state.sublist(0, index),
        item.copyWith(quantity: quantity),
        ...state.sublist(index + 1),
      ];
    }
  }

  void clearCart() {
    state = [];
  }
}

// Global cart provider
final cartProvider = NotifierProvider<CartNotifier, List<CartItem>>(CartNotifier.new);

// Calculated providers for checkout/bill details
final cartItemCountProvider = Provider<int>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0, (sum, item) => sum + item.quantity);
});

final cartItemTotalProvider = Provider<double>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0.0, (sum, item) => sum + item.totalPrice);
});

final cartOriginalTotalProvider = Provider<double>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0.0, (sum, item) => sum + item.totalOriginalPrice);
});

final cartSavingsProvider = Provider<double>((ref) {
  final itemTotal = ref.watch(cartItemTotalProvider);
  final originalTotal = ref.watch(cartOriginalTotalProvider);
  final savings = originalTotal - itemTotal;
  return savings > 0 ? savings : 0.0;
});

final cartDeliveryChargeProvider = Provider<double>((ref) {
  final itemTotal = ref.watch(cartItemTotalProvider);
  if (itemTotal == 0) return 0.0;
  // Let's assume delivery is flat ₹30 as in the design
  return 30.0;
});

final cartTotalToPayProvider = Provider<double>((ref) {
  final itemTotal = ref.watch(cartItemTotalProvider);
  final deliveryCharge = ref.watch(cartDeliveryChargeProvider);
  return itemTotal + deliveryCharge;
});
