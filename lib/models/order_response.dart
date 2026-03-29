import 'package:greenscore_app/models/order.dart';

class OrderResponse {
  const OrderResponse({
    required this.message,
    required this.order,
    required this.totalPoints,
  });

  final String message;
  final Order order;
  final int totalPoints;

  factory OrderResponse.fromJson(Map<String, dynamic> json) {
    return OrderResponse(
      message: (json['message'] ?? '').toString(),
      order: Order.fromJson(json['order'] as Map<String, dynamic>),
      totalPoints: _toInt(json['totalPoints']),
    );
  }

  static int _toInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'order': order.toJson(),
      'totalPoints': totalPoints,
    };
  }

  @override
  String toString() =>
      'OrderResponse(message=$message, totalPoints=$totalPoints)';
}

class OrdersListResponse {
  const OrdersListResponse({
    required this.orders,
    required this.count,
    required this.page,
    required this.limit,
  });

  final List<Order> orders;
  final int count;
  final int page;
  final int limit;

  factory OrdersListResponse.fromJson(Map<String, dynamic> json) {
    return OrdersListResponse(
      orders: _parseOrders(json['orders']),
      count: _toInt(json['count']),
      page: _toInt(json['page']),
      limit: _toInt(json['limit']),
    );
  }

  static List<Order> _parseOrders(dynamic data) {
    if (data is List) {
      return data
          .map((dynamic item) => Order.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    return <Order>[];
  }

  static int _toInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  Map<String, dynamic> toJson() {
    return {
      'orders': orders.map((Order o) => o.toJson()).toList(),
      'count': count,
      'page': page,
      'limit': limit,
    };
  }

  @override
  String toString() => 'OrdersListResponse(count=$count, page=$page)';
}
