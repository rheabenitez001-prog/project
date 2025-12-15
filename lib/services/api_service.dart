import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';
import '../models/category.dart';
import '../models/cart_item.dart';
import '../variables.dart';

class ApiService {
  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  //update user profile
  static Future<Map<String, dynamic>> updateProfile({
    required String token,
    required String name,
    required String email,
    required String phone,
    required String address,
  }) async {
    final url = Uri.parse('$baseUrl/user/profile');
    final response = await http.put(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({
        'name': name,
        'email': email,
        'phone': phone,
        'address': address,
      }),
    );
    if (response.statusCode == 200) {
      final responseBody = json.decode(response.body);
      return responseBody['user'];
    } else if (response.statusCode == 401) {
      throw Exception('Unauthorized. Token may be expired.');
    } else {
      final errorBody = json.decode(response.body);
      throw Exception(
        'Failed to update profile: ${errorBody['message'] ?? response.statusCode}',
      );
    }
  }

  // fetch categories
  static Future<List<Category>> getCategories({required String token}) async {
    final url = Uri.parse('$baseUrl/categories');
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      final List list = decoded is Map ? decoded['data'] : decoded;
      return list.map((json) => Category.fromJson(json)).toList();
    } else {
      throw Exception(
        'Failed to load categories: Status ${response.statusCode}',
      );
    }
  }

  // fetch products
  static Future<List<Product>> getProducts({required String token}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/products'),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final List list = decoded is Map ? decoded['data'] : decoded;
        return list
            .map((e) => Product.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      } else {
        throw Exception('Failed to load products: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching products: ${e.toString()}');
    }
  }

  /// submit cart as online order.
  static Future<void> submitOnlineOrder({
    required List<CartItem> cartItems,
    required double totalAmount,
    required String customerName,
    required String customerContact,
  }) async {
    if (cartItems.isEmpty) {
      throw Exception('Cannot place an empty order.');
    }
    final itemsPayload = cartItems
        .map(
          (item) => {
            'product_id': item.product.id,
            'quantity': item.quantity,
            'unit_price': item.product.sellingPrice,
          },
        )
        .toList();
    final saleData = {
      'sale_date': DateTime.now().toIso8601String().split('T')[0],
      'sale_type': 'online',
      'total_amount': totalAmount,
      'customer_name': customerName,
      'customer_contact': customerContact,
      'items': itemsPayload,
    };
    final result = await createSale(saleData);
    if (!result['success']) {
      throw Exception(result['message'] ?? 'Failed to complete order.');
    }
  }

  //create sale/order
  static Future<Map<String, dynamic>> createSale(
    Map<String, dynamic> saleData,
  ) async {
    try {
      final token = await _getToken();
      if (token == null) {
        return {
          'success': false,
          'message': 'Authentication token missing. Please log in.',
          'error': 'Unauthorized',
        };
      }
      final endpoint = saleData['sale_type'] == 'online'
          ? '$baseUrl/owner/online-orders'
          : '$baseUrl/owner/sales';
      final response = await http.post(
        Uri.parse(endpoint),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(saleData),
      );
      final responseBody = json.decode(response.body);
      if (response.statusCode == 201 || response.statusCode == 200) {
        return {
          'success': true,
          'message': responseBody['message'] ?? 'Sale created successfully.',
        };
      } else {
        return {
          'success': false,
          'message': responseBody['message'] ?? 'Failed to complete sale.',
          'error': responseBody['errors'] != null
              ? jsonEncode(responseBody['errors'])
              : responseBody['error'] ?? responseBody['message'],
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }
}
