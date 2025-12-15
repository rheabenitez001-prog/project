import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoggedin = false;
  Map<String, dynamic>? _user;

  String? _token;
  bool get isLoggedin => _isLoggedin;
  Map<String, dynamic>? get user => _user;

  String? get token => _token;

  AuthProvider() {
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString('token');
    _token = token;

    final userJson = prefs.getString('user');
    _isLoggedin = token != null;

    if (userJson != null) {
      try {
        _user = jsonDecode(userJson);
      } catch (_) {
        _user = null;
      }
    }
    notifyListeners();
  }

  //update user info
  void setUser(Map<String, dynamic> userData) async {
    _user = userData;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user', jsonEncode(userData));
    notifyListeners();
  }

  // Login
  Future<Map<String, dynamic>> login(String email, String password) async {
    final result = await AuthService.login(email, password);
    if (result['success'] == true) {
      _isLoggedin = true;
      _user = result['user'];

      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString('token');

      notifyListeners();
    }
    return result;
  }

  // Register
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String phone,
    required String address,
    required String password,
    required String passwordConfirmation,
  }) async {
    final result = await AuthService.register(
      name: name,
      email: email,
      phone: phone,
      address: address,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );

    if (result['success'] == true) {
      _isLoggedin = true;
      _user = result['user'];

      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString('token');
      notifyListeners();
    }
    return result;
  }

  // Logout user
  Future<void> logout() async {
    await AuthService.logout();
    _isLoggedin = false;
    _user = null;
    _token = null;
    notifyListeners();
  }
}
