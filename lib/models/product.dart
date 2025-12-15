class Product {
  final int id;
  final String sku;
  final String name;
  final double sellingPrice;
  final double currentStock;
  final int productCategoryId;
  final int brandId;
  final String categoryName;
  final String? imageUrl;
  final String? brandName;
  final String baseUnit;

  double get price => sellingPrice;

  Product({
    required this.id,
    required this.sku,
    required this.name,
    required this.sellingPrice,
    required this.currentStock,
    required this.productCategoryId,
    required this.brandId,
    required this.categoryName,
    required this.baseUnit,
    this.imageUrl,
    this.brandName,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    double parseToDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString()) ?? 0.0;
    }

    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString()) ?? 0;
    }

    final String categoryNameValue =
        (json['category'] != null && json['category']['name'] != null)
        ? json['category']['name'] as String
        : 'Uncategorized';

    return Product(
      id: parseInt(json['id']),
      sku: json['sku'] as String? ?? 'N/A',
      name: json['name'] as String? ?? 'Unknown Product',
      sellingPrice: parseToDouble(json['selling_price']),
      currentStock: parseToDouble(json['current_stock']),
      productCategoryId: parseInt(json['product_category_id']),
      brandId: parseInt(json['brand_id']),
      categoryName: categoryNameValue,
      baseUnit: json['base_unit']?.toString() ?? 'pc',
      imageUrl: json['image_url'] as String?,
      brandName: (json['brand'] != null && json['brand']['name'] != null)
          ? json['brand']['name'] as String
          : null,
    );
  }
}
