import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class ProductListProvider extends ChangeNotifier {
  List<Product> _products = [];
  bool _isLoading = true;
  String? _errorMessage;

  // getters
  List<Product> get products => _products;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // data fetching
  ProductListProvider() {
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token');

      if (token == null) {
        _errorMessage = 'Authentication token is missing. Please log in.';
        return;
      }

      _products = await ApiService.getProducts(token: token);
    } catch (e) {
      _errorMessage = 'Error fetching products: ${e.toString()}';
      _products = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshProducts() => fetchProducts();
}
