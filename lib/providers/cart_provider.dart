import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/cart_item.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _cartItems = [];

  List<CartItem> get cartItems => _cartItems;
  int get cartItemCount =>
      _cartItems.fold<int>(0, (sum, item) => sum + item.quantity);

  // item qty.
  void setQuantity(Product product, int quantity) {
    int index = _cartItems.indexWhere((item) => item.product.id == product.id);

    if (quantity <= 0) {
      if (index != -1) {
        _cartItems.removeAt(index);
      }
    } else if (quantity > product.currentStock) {
      return;
    } else {
      if (index != -1) {
        // Update existing item
        _cartItems[index] = CartItem(product: product, quantity: quantity);
      } else {
        // Add item
        _cartItems.add(CartItem(product: product, quantity: quantity));
      }
    }
    notifyListeners();
  }

  // Adds unit
  void addToCart(Product product) {
    int index = _cartItems.indexWhere((item) => item.product.id == product.id);

    if (index != -1) {
      final existingItem = _cartItems[index];
      setQuantity(product, existingItem.quantity + 1);
    } else {
      setQuantity(product, 1);
    }
  }

  void incrementQuantity(int productId) {
    final itemIndex = _cartItems.indexWhere(
      (item) => item.product.id == productId,
    );
    if (itemIndex >= 0) {
      final item = _cartItems[itemIndex];
      addToCart(item.product);
    }
  }

  void decrementQuantity(int productId) {
    final itemIndex = _cartItems.indexWhere(
      (item) => item.product.id == productId,
    );
    if (itemIndex >= 0) {
      final item = _cartItems[itemIndex];
      setQuantity(item.product, item.quantity - 1);
    }
  }

  void removeFromCart(Product product) {
    _cartItems.removeWhere((item) => item.product.id == product.id);
    notifyListeners();
  }

  double get totalPrice {
    return _cartItems.fold(0.0, (total, item) => total + item.totalPrice);
  }

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }
}
