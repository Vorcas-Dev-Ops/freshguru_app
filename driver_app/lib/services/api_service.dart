import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/customer.dart';
import '../models/driver.dart';
import '../models/product.dart';
import '../models/order.dart';

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:5000/api'; // Update for real device

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  Future<void> clearAuth() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  Map<String, String> _getHeaders(String? token) {
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Auth Methods (Customer)
  Future<Map<String, dynamic>> loginCustomer(String mobile, String otp) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/customer/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'mobile_number': mobile, 'otp': otp}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      await saveToken(data['token']);
      return data;
    } else {
      throw Exception(jsonDecode(response.body)['message']);
    }
  }

  // Auth Methods (Driver)
  Future<bool> checkDriver(String mobile) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/driver/check'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'mobile_number': mobile}),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      throw Exception(jsonDecode(response.body)['message']);
    }
  }

  Future<Map<String, dynamic>> loginDriver(String mobile, String otp) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/driver/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'mobile_number': mobile, 'otp': otp}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      await saveToken(data['token']);
      return data;
    } else {
      throw Exception(jsonDecode(response.body)['message']);
    }
  }

  // Product Methods
  Future<List<Product>> getProducts() async {
    final token = await getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/products'),
      headers: _getHeaders(token),
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((item) => Product.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load products');
    }
  }

  // Order Methods
  Future<Order> placeOrder(List<Map<String, dynamic>> items, String paymentType) async {
    final token = await getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/orders'),
      headers: _getHeaders(token),
      body: jsonEncode({'items': items, 'payment_type': paymentType}),
    );

    if (response.statusCode == 201) {
      return Order.fromJson(jsonDecode(response.body));
    } else {
      throw Exception(jsonDecode(response.body)['message']);
    }
  }

  // Driver Methods
  Future<Map<String, dynamic>> getMyRoute() async {
    final token = await getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/routes/my-route'),
      headers: _getHeaders(token),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load route');
    }
  }

  Future<void> completeDelivery(String orderId, Map<String, dynamic> deliveryData) async {
    final token = await getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/drivers/orders/$orderId/complete'),
      headers: _getHeaders(token),
      body: jsonEncode(deliveryData),
    );

    if (response.statusCode != 200) {
      throw Exception(jsonDecode(response.body)['message']);
    }
  }
}
