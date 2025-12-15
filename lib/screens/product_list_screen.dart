import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import 'product_detail_screen.dart';

class ProductListScreen extends StatelessWidget {
  final String? categoryName;

  const ProductListScreen({super.key, this.categoryName});

  @override
  Widget build(BuildContext context) {
    final List<Product> allProducts = context.watch<List<Product>>();
    final List<Product> productsToDisplay = categoryName == null
        ? allProducts
        : allProducts
              .where(
                (product) =>
                    product.categoryName.toLowerCase() ==
                    categoryName!.toLowerCase(),
              )
              .toList();

    final String screenTitle = categoryName ?? 'All Products';
    return Scaffold(
      //  specific category
      appBar: categoryName != null ? AppBar(title: Text(screenTitle)) : null,
      body: productsToDisplay.isEmpty
          ? Center(
              child: Text(
                'No products found in "$screenTitle".',
                style: const TextStyle(fontSize: 16),
              ),
            )
          : ProductGridView(products: productsToDisplay),
    );
  }
}

class ProductGridView extends StatelessWidget {
  final List<Product> products;
  const ProductGridView({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    const double desktopBreakpoint = 600.0;
    const int mobileAxisCount = 2;
    const int desktopAxisCount = 4;
    final crossAxisCount = screenWidth >= desktopBreakpoint
        ? desktopAxisCount
        : mobileAxisCount;

    return GridView.builder(
      padding: const EdgeInsets.all(10),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: 0.70,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        return ProductGridItem(product: products[index]);
      },
    );
  }
}

class ProductGridItem extends StatelessWidget {
  final Product product;
  const ProductGridItem({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();
    final isAvailable = product.currentStock > 0;

    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (ctx) => ProductDetailScreen(product: product),
          ),
        );
      },
      child: Card(
        elevation: 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // img
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    product.imageUrl ?? 'https://via.placeholder.com/150',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.image_not_supported,
                      size: 50,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),
            ),
            // details
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        product.sellingPrice.toStringAsFixed(2),
                        style: TextStyle(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.add_shopping_cart,
                          size: 20,
                          color: isAvailable
                              ? Theme.of(context).primaryColor
                              : Colors.grey,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: isAvailable
                            ? () {
                                cart.addToCart(product);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '${product.name} added to cart!',
                                    ),
                                  ),
                                );
                              }
                            : null,
                      ),
                    ],
                  ),
                  Text(
                    'Stock: ${product.currentStock.toInt()}',
                    style: TextStyle(
                      fontSize: 12,
                      color: isAvailable ? Colors.green : Colors.red,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
