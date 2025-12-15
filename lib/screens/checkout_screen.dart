import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:rflutter_alert/rflutter_alert.dart';
import '../providers/cart_provider.dart';
import '../services/api_service.dart';
import '../models/cart_item.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const double sackSizeKg = 50.0;
  final Map<int, String> _itemUnit = {};

  bool _isProcessing = false;
  final DateTime _saleDate = DateTime.now();
  final String _saleType = 'online';
  final _formKey = GlobalKey<FormState>();
  final _customerNameController = TextEditingController();
  final _customerContactController = TextEditingController();
  final _deliveryAddressController = TextEditingController();

  @override
  void dispose() {
    _customerNameController.dispose();
    _customerContactController.dispose();
    _deliveryAddressController.dispose();
    super.dispose();
  }

  // calculate unit price
  double _calculateEffectiveUnitPrice(CartItem item, String unit) {
    if (unit == 'sack') {
      return item.product.sellingPrice * sackSizeKg;
    }
    return item.product.sellingPrice;
  }

  // final price for a cart item
  double _calculateItemPrice(CartItem item) {
    final unit = _itemUnit[item.product.id] ?? 'kg';
    final effectiveUnitPrice = _calculateEffectiveUnitPrice(item, unit);
    return item.quantity * effectiveUnitPrice;
  }

  // cart total
  double _calculateCartTotal(List<CartItem> items) {
    return items.fold(0.0, (sum, item) => sum + _calculateItemPrice(item));
  }

  Future<bool?> _showConfirmationDialog(String title, String content) async {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          title,
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<bool> _showSweetAlertConfirmation(double totalAmount) async {
    bool confirmed = false;
    await Alert(
      context: context,
      type: AlertType.warning,
      title: "CONFIRM SALE",
      desc:
          "The total amount is ${totalAmount.toStringAsFixed(2)}. Do you want to proceed with this transaction?",
      buttons: [
        DialogButton(
          onPressed: () {
            confirmed = false;
            Navigator.pop(context);
          },
          color: Colors.grey,
          child: const Text(
            "Cancel",
            style: TextStyle(color: Colors.white, fontSize: 20),
          ),
        ),
        DialogButton(
          onPressed: () {
            confirmed = true;
            Navigator.pop(context);
          },
          color: Theme.of(context).colorScheme.primary,
          child: const Text(
            "Place Order",
            style: TextStyle(color: Colors.white, fontSize: 20),
          ),
        ),
      ],
    ).show();
    return confirmed;
  }

  // item list
  Widget _buildCartItemList(List<CartItem> items, CartProvider cart) {
    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 20, bottom: 20),
        child: Center(
          child: Text(
            'Your cart is empty. Add items from the product list.',
            style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
          ),
        ),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final currentUnit = _itemUnit[item.product.id] ?? 'kg';
        final effectiveUnitPrice = _calculateEffectiveUnitPrice(
          item,
          currentUnit,
        );
        final totalPrice = _calculateItemPrice(item);

        if (!_itemUnit.containsKey(item.product.id)) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            setState(() {
              _itemUnit[item.product.id] = 'kg';
            });
          });
        }
        return Dismissible(
          key: ValueKey(item.product.id),
          direction: DismissDirection.endToStart,
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          confirmDismiss: (direction) async {
            return await _showConfirmationDialog(
              'Remove Item?',
              'Are you sure you want to remove ${item.product.name} from the cart?',
            );
          },
          onDismissed: (direction) {
            final productName = item.product.name;
            cart.removeFromCart(item.product);
            _itemUnit.remove(item.product.id);

            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Removed $productName.'),
                backgroundColor: Colors.red,
              ),
            );
          },
          child: ListTile(
            title: Text(item.product.name),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Qty: ${item.quantity} $currentUnit x ${effectiveUnitPrice.toStringAsFixed(2)}',
                ),
                Text(
                  '1 kg Price: ${item.product.sellingPrice.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ToggleButtons(
                  isSelected: [currentUnit == 'kg', currentUnit == 'sack'],
                  onPressed: (index) {
                    final newUnit = index == 0 ? 'kg' : 'sack';
                    setState(() {
                      _itemUnit[item.product.id] = newUnit;
                    });
                  },
                  borderRadius: BorderRadius.circular(4),
                  selectedColor: Colors.white,
                  fillColor: Theme.of(context).colorScheme.secondary,
                  color: Theme.of(context).colorScheme.secondary,
                  constraints: const BoxConstraints(
                    minHeight: 30.0,
                    minWidth: 40.0,
                  ),
                  children: const <Widget>[
                    Text(
                      'KG',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'SACK',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 10),
                Text(
                  totalPrice.toStringAsFixed(2),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _handlePlaceOrder() async {
    final cart = context.read<CartProvider>();
    final totalAmount = _calculateCartTotal(cart.cartItems);

    if (cart.cartItems.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cannot place an empty order.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }
    // validation
    if (_formKey.currentState != null && !_formKey.currentState!.validate()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please correct the information errors.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }
    final confirmed = await _showSweetAlertConfirmation(totalAmount);
    if (!confirmed) {
      return;
    }

    final items = cart.cartItems;
    if (mounted) setState(() => _isProcessing = true);

    final saleData = {
      'sale_date': DateFormat('yyyy-MM-dd').format(_saleDate),
      'sale_type': _saleType,
      'customer_name': _customerNameController.text.trim().isEmpty
          ? null
          : _customerNameController.text.trim(),
      'customer_contact': _customerContactController.text.trim().isEmpty
          ? null
          : _customerContactController.text.trim(),
      'delivery_address': _deliveryAddressController.text.trim().isNotEmpty
          ? _deliveryAddressController.text.trim()
          : null,

      'total_amount': totalAmount,
      'items': items.map((CartItem item) {
        final unit = _itemUnit[item.product.id] ?? 'kg';
        final effectiveUnitPrice = _calculateEffectiveUnitPrice(item, unit);
        return {
          'product_id': item.product.id,
          'quantity': unit == 'sack'
              ? item.quantity * sackSizeKg
              : item.quantity,
          'unit_price': effectiveUnitPrice,
          'base_unit': unit,
          'item_total': _calculateItemPrice(item),
        };
      }).toList(),
    };

    try {
      final result = await ApiService.createSale(saleData);
      if (!mounted) return;
      if (result['success'] == true) {
        cart.clearCart();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sale completed successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).popUntil((route) => route.isFirst);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Failed to complete sale.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error during sale: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final primaryColor = Theme.of(context).colorScheme.primary;
    final totalAmount = _calculateCartTotal(cart.cartItems);

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout Details'), elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Order Summary (${cart.cartItems.length} items)',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const Divider(height: 10, thickness: 1),
              _buildCartItemList(cart.cartItems, cart),
              const Divider(height: 20, thickness: 1),

              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Sale Date: **${DateFormat('dd/MM/yyyy').format(_saleDate)}**',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.black54,
                  ),
                ),
                trailing: const Icon(Icons.calendar_today, color: Colors.grey),
              ),
              const SizedBox(height: 20),

              // customer details
              Text(
                'Customer Details (Required)',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _customerNameController,
                decoration: const InputDecoration(
                  labelText: 'Customer Name ',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final trimmedValue = value?.trim();
                  if (trimmedValue == null || trimmedValue.isEmpty) {
                    return 'Customer Name is required.';
                  }
                  final nameRegex = RegExp(r'^[a-zA-Z\s]+$');
                  if (!nameRegex.hasMatch(trimmedValue)) {
                    return 'Name must contain letters and spaces only.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _customerContactController,
                decoration: const InputDecoration(
                  labelText: 'Contact Number',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  final trimmedValue = value?.trim();
                  if (trimmedValue == null || trimmedValue.isEmpty) {
                    return 'Contact Number is required.';
                  }
                  final phoneRegex = RegExp(r'^\d{11}$');
                  if (!phoneRegex.hasMatch(trimmedValue)) {
                    return 'Contact Number must be exactly 11 digits.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 30),

              const Text(
                'Delivery Address ',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _deliveryAddressController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Full Delivery Address',
                  border: OutlineInputBorder(),
                  helperText: 'input valid complete address.',
                ),
                validator: (value) {
                  final trimmedValue = value?.trim();
                  if (trimmedValue == null || trimmedValue.length < 10) {
                    return 'Input complete delivery address.).';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),

      // total
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Amount:',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  totalAmount.toStringAsFixed(2),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isProcessing || cart.cartItems.isEmpty
                    ? null
                    : _handlePlaceOrder,
                style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
                child: _isProcessing
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Text(
                        'Confirm Sale',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
