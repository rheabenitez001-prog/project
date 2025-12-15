import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lakson/models/product.dart';
import 'package:lakson/providers/cart_provider.dart';

class ProductScreen extends StatelessWidget {
  final Product product;

  const ProductScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    //  stock details
    final isAvailable = product.currentStock > 0;
    final stockText = isAvailable
        ? 'In Stock: ${product.currentStock.toInt()}'
        : 'Out of Stock';
    final stockColor = isAvailable ? Colors.green : Colors.red;

    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              product.categoryName,
              style: const TextStyle(
                fontSize: 16,
                fontStyle: FontStyle.italic,
                color: Colors.blueGrey,
              ),
            ),
            const SizedBox(height: 16),
            //  price
            Text(
              product.sellingPrice.toStringAsFixed(2),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            // current stock
            Text(
              stockText,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: stockColor,
              ),
            ),
            const SizedBox(height: 24),
            // Add to Cart btn
            ElevatedButton(
              onPressed: isAvailable
                  ? () {
                      context.read<CartProvider>().addToCart(product);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Added to cart')),
                      );
                    }
                  : null,
              child: Text(isAvailable ? 'Add to Cart' : 'Out of Stock'),
            ),
          ],
        ),
      ),
    );
  }
}
