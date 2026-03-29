class Order {
  const Order({
    required this.id,
    required this.userId,
    required this.products,
    required this.address,
    required this.totalPoints,
    required this.status,
    required this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String userId;
  final List<OrderProduct> products;
  final String address;
  final int totalPoints;
  final String status; // pending, accepted, rejected
  final DateTime createdAt;
  final DateTime? updatedAt;

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: (json['_id'] ?? '').toString(),
      userId: (json['userId'] ?? json['user'] ?? '').toString(),
      products: _parseProducts(json['products']),
      address: (json['address'] ?? '').toString(),
      totalPoints: _toInt(json['totalPoints']),
      status: (json['status'] ?? 'pending').toString(),
      createdAt: _parseDateTime(json['createdAt']),
      updatedAt: json['updatedAt'] != null
          ? _parseDateTime(json['updatedAt'])
          : null,
    );
  }

  static List<OrderProduct> _parseProducts(dynamic data) {
    if (data is List) {
      return data
          .map(
            (dynamic item) =>
                OrderProduct.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    }
    return <OrderProduct>[];
  }

  static DateTime _parseDateTime(dynamic date) {
    if (date is String) {
      return DateTime.parse(date);
    }
    return DateTime.now();
  }

  static int _toInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'userId': userId,
      'products': products.map((OrderProduct p) => p.toJson()).toList(),
      'address': address,
      'totalPoints': totalPoints,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  Order copyWith({
    String? id,
    String? userId,
    List<OrderProduct>? products,
    String? address,
    int? totalPoints,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Order(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      products: products ?? this.products,
      address: address ?? this.address,
      totalPoints: totalPoints ?? this.totalPoints,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() =>
      'Order(id=$id, userId=$userId, address=$address, totalPoints=$totalPoints, status=$status, products=${products.length})';
}

class OrderProduct {
  const OrderProduct({
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
  });

  final String productId;
  final String productName;
  final double price;
  final int quantity;

  factory OrderProduct.fromJson(Map<String, dynamic> json) {
    return OrderProduct(
      productId: (json['product'] ?? json['productId'] ?? '').toString(),
      productName: (json['productName'] ?? '').toString(),
      price: _toDouble(json['price']),
      quantity: _toInt(json['quantity']),
    );
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int _toInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  Map<String, dynamic> toJson() {
    return {
      'product': productId,
      'productName': productName,
      'price': price,
      'quantity': quantity,
    };
  }

  @override
  String toString() =>
      'OrderProduct(productId=$productId, productName=$productName, quantity=$quantity)';
}
