import 'dart:convert';
import 'dart:developer';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:greenscore_app/models/order.dart';
import 'package:greenscore_app/models/order_response.dart';
import 'package:greenscore_app/services/auth_service.dart';

class OrderService {
  OrderService({http.Client? client, String? baseUrl, AuthService? authService})
    : _client = client ?? http.Client(),
      _baseUrl =
          baseUrl ?? dotenv.env['API_BASE_URL'] ?? 'http://192.168.1.24:3000',
      _authService = authService ?? AuthService();

  final http.Client _client;
  final String _baseUrl;
  final AuthService _authService;

  /// Créer une nouvelle commande
  Future<OrderResponse> createOrder({
    required List<OrderProduct> products,
    required String address,
  }) async {
    final String? token = await _authService.getToken();
    if (token == null) {
      throw OrderException('No authentication token found');
    }

    final Uri uri = Uri.parse('$_baseUrl/api/orders');
    final Map<String, dynamic> body = {
      'products': products.map((OrderProduct p) {
        return {'product': p.productId, 'quantity': p.quantity};
      }).toList(),
      'address': address,
    };

    log('Creating order with ${products.length} products at address: $address');

    final http.Response response = await _client.post(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );

    log('Create order response status: ${response.statusCode}');
    log('Create order response body: ${response.body}');

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw OrderException(_parseErrorMessage(response.body));
    }

    final dynamic decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const OrderException('Invalid response format');
    }

    return OrderResponse.fromJson(decoded);
  }

  /// Récupérer toutes les commandes de l'utilisateur
  Future<OrdersListResponse> getMyOrders({
    String? status,
    int page = 1,
    int limit = 10,
  }) async {
    final String? token = await _authService.getToken();
    if (token == null) {
      throw OrderException('No authentication token found');
    }

    final Map<String, dynamic> queryParams = {
      'page': page.toString(),
      'limit': limit.toString(),
    };

    if (status != null && status.isNotEmpty) {
      queryParams['status'] = status;
    }

    final Uri uri = Uri.parse(
      '$_baseUrl/api/orders/my-orders',
    ).replace(queryParameters: queryParams);

    log('Fetching my orders: page=$page, limit=$limit, status=$status');

    final http.Response response = await _client.get(
      uri,
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    log('Get my orders response status: ${response.statusCode}');
    log('Get my orders response body: ${response.body}');

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw OrderException(_parseErrorMessage(response.body));
    }

    final dynamic decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const OrderException('Invalid response format');
    }

    return OrdersListResponse.fromJson(decoded);
  }

  /// Récupérer une commande par son ID
  Future<Order> getOrderById(String orderId) async {
    final String? token = await _authService.getToken();
    if (token == null) {
      throw OrderException('No authentication token found');
    }

    final Uri uri = Uri.parse('$_baseUrl/api/orders/$orderId');

    log('Fetching order with id: $orderId');

    final http.Response response = await _client.get(
      uri,
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    log('Get order by id response status: ${response.statusCode}');
    log('Get order by id response body: ${response.body}');

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw OrderException(_parseErrorMessage(response.body));
    }

    final dynamic decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const OrderException('Invalid response format');
    }

    // Extraire l'ordre si l'API l'enveloppe
    final Map<String, dynamic> orderData =
        decoded['order'] is Map<String, dynamic>
        ? decoded['order'] as Map<String, dynamic>
        : decoded;

    return Order.fromJson(orderData);
  }

  String _parseErrorMessage(String responseBody) {
    try {
      final dynamic decoded = jsonDecode(responseBody);
      if (decoded is Map<String, dynamic>) {
        if (decoded['message'] is String) {
          return decoded['message'];
        }
        if (decoded['error'] is String) {
          return decoded['error'];
        }
      }
    } catch (_) {
      // Ignore JSON parse errors
    }
    return 'An error occurred. Please try again.';
  }
}

class OrderException implements Exception {
  const OrderException(this.message);

  final String message;

  @override
  String toString() => message;
}
