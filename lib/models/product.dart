class Product {
  const Product({
    required this.id,
    required this.productName,
    required this.price,
    required this.imageLink,
    required this.description,
    required this.stock,
    required this.category,
  });

  final String id;
  final String productName;
  final double price;
  final String imageLink;
  final String description;
  final int stock;
  final String category;

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['_id'] ?? '').toString(),
      productName: (json['productName'] ?? 'Unnamed product').toString(),
      price: _toDouble(json['price']),
      imageLink: (json['imageLink'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      stock: _toInt(json['stock']),
      category: (json['category'] ?? 'Unknown').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'productName': productName,
      'price': price,
      'imageLink': imageLink,
      'description': description,
      'stock': stock,
      'category': category,
    };
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int _toInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
