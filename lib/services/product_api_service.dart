import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:greenscore_app/models/product_response.dart';

class ProductApiService {
  ProductApiService({http.Client? client, String? baseUrl, String? jwtToken})
    : _client = client ?? http.Client(),
      _baseUrl =
          baseUrl ?? dotenv.env['API_BASE_URL'] ?? 'http://192.168.1.24:3000',
      _jwtToken = jwtToken ?? dotenv.env['API_JWT_TOKEN'] ?? '';

  final http.Client _client;
  final String _baseUrl;
  final String _jwtToken;

  String get baseUrl => _baseUrl;

  Future<ProductResponse> fetchProducts({
    String? search,
    String? category,
    double? minPrice,
    double? maxPrice,
    int? page,
    int? limit,
  }) async {
    final Map<String, String> queryParameters = <String, String>{
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      if (category != null && category.trim().isNotEmpty)
        'category': category.trim(),
      if (minPrice != null) 'minPrice': minPrice.toString(),
      if (maxPrice != null) 'maxPrice': maxPrice.toString(),
      if (page != null) 'page': page.toString(),
      if (limit != null) 'limit': limit.toString(),
    };

    final Uri uri = Uri.parse(
      '$_baseUrl/api/products',
    ).replace(queryParameters: queryParameters);

    final Map<String, String> headers = <String, String>{
      'Accept': 'application/json',
      if (_jwtToken.isNotEmpty) 'Authorization': 'Bearer $_jwtToken',
    };

    final http.Response response = await _client.get(uri, headers: headers);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ProductApiException(
        'API error ${response.statusCode}: ${response.body}',
      );
    }

    final dynamic decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw const ProductApiException('Unexpected API response format.');
    }

    return ProductResponse.fromJson(decoded);
  }
}

class ProductApiException implements Exception {
  const ProductApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
