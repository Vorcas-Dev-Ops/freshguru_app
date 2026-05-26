import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product.dart';
import './auth_provider.dart';

final productsProvider = FutureProvider<List<Product>>((ref) async {
  final apiService = ref.watch(apiServiceProvider);
  return apiService.getProducts();
});
