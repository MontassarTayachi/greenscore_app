import 'package:greenscore_app/models/product.dart';

class ProductResponse {
  const ProductResponse({required this.count, required this.products});

  final int count;
  final List<Product> products;

  factory ProductResponse.fromJson(Map<String, dynamic> json) {
    final dynamic rawProducts = json['products'];
    final List<dynamic> productsData = rawProducts is List<dynamic>
        ? rawProducts
        : <dynamic>[];

    return ProductResponse(
      count: _toInt(json['count']),
      products: productsData
          .whereType<Map<String, dynamic>>()
          .map(Product.fromJson)
          .toList(),
    );
  }

  static int _toInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
