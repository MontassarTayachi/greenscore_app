import 'dart:convert';
import 'dart:developer';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:greenscore_app/models/auth_response.dart';
import 'package:greenscore_app/models/user.dart';

class AuthService {
  AuthService({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl =
          baseUrl ?? dotenv.env['API_BASE_URL'] ?? 'http://192.168.1.24:3000';

  final http.Client _client;
  final String _baseUrl;
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';

  Future<String?> getToken() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<User?> getCachedUser() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? userJson = prefs.getString(_userKey);
    if (userJson == null) return null;

    try {
      final dynamic decoded = jsonDecode(userJson);
      if (decoded is Map<String, dynamic>) {
        print('Loaded user from cache: ${User.fromJson(decoded).toString()}');
        return User.fromJson(decoded);
      }
    } catch (_) {
      // Ignore JSON parse errors
    }
    return null;
  }

  Future<void> _saveToken(String token) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    log('Token saved: ${token.substring(0, 20)}...');
  }

  Future<void> _saveUser(User user) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String userJson = jsonEncode(user.toJson());
    await prefs.setString(_userKey, userJson);
    log('User saved to SharedPreferences: $user');
  }

  Future<AuthResponse> register({
    required String name,
    required String identifier,
    required String password,
    String phone = '',
  }) async {
    final Uri uri = Uri.parse('$_baseUrl/api/users/register');
    final Map<String, dynamic> body = {
      'name': name,
      'identifier': identifier,
      'password': password,
      'phone': phone,
    };

    log('Registering user: name=$name, identifier=$identifier, phone=$phone');

    final http.Response response = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    log('Register response status: ${response.statusCode}');
    log('Register response body: ${response.body}');

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthException(_parseErrorMessage(response.body));
    }

    final dynamic decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const AuthException('Invalid response format');
    }

    final AuthResponse authResponse = AuthResponse.fromJson(decoded);
    log('AuthResponse user: ${authResponse.user}');
    await _saveToken(authResponse.token);
    await _saveUser(authResponse.user);
    return authResponse;
  }

  Future<AuthResponse> login({
    required String identifier,
    required String password,
  }) async {
    final Uri uri = Uri.parse('$_baseUrl/api/users/login');
    final Map<String, dynamic> body = {
      'identifier': identifier,
      'password': password,
    };

    log('Logging in user: identifier=$identifier');

    final http.Response response = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    log('Login response status: ${response.statusCode}');
    log('Login response body: ${response.body}');

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthException(_parseErrorMessage(response.body));
    }

    final dynamic decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const AuthException('Invalid response format');
    }

    final AuthResponse authResponse = AuthResponse.fromJson(decoded);
    log('AuthResponse user: ${authResponse.user}');
    await _saveToken(authResponse.token);
    await _saveUser(authResponse.user);
    return authResponse;
  }

  Future<User> getProfile() async {
    final String? token = await getToken();
    if (token == null) {
      throw const AuthException('No authentication token found');
    }

    log('Fetching profile with token: ${token.substring(0, 20)}...');

    final Uri uri = Uri.parse('$_baseUrl/api/users/profile');
    final http.Response response = await _client.get(
      uri,
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    log('Profile response status: ${response.statusCode}');
    log('Profile response body: ${response.body}');

    if (response.statusCode < 200 || response.statusCode >= 300) {
      if (response.statusCode == 401) {
        await logout();
      }
      throw AuthException(_parseErrorMessage(response.body));
    }

    final dynamic decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const AuthException('Invalid response format');
    }

    // Extraire les données utilisateur de l'enveloppe 'user' si elle existe
    Map<String, dynamic> userData;
    if (decoded['user'] is Map<String, dynamic>) {
      userData = decoded['user'] as Map<String, dynamic>;
    } else {
      userData = decoded;
    }

    log('Extracted user data: $userData');

    final User user = User.fromJson(userData);
    log('User from profile: $user');
    await _saveUser(user);
    return user;
  }

  Future<User> updateProfile({required String name, String phone = ''}) async {
    final String? token = await getToken();
    if (token == null) {
      throw const AuthException('No authentication token found');
    }

    log('Updating profile with name: $name, phone: $phone');

    final Uri uri = Uri.parse('$_baseUrl/api/users/profile');
    final Map<String, dynamic> body = {'name': name, 'phone': phone};

    final http.Response response = await _client.put(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );

    log('Update profile response status: ${response.statusCode}');
    log('Update profile response body: ${response.body}');

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthException(_parseErrorMessage(response.body));
    }

    final dynamic decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const AuthException('Invalid response format');
    }

    // Extraire les données utilisateur de l'enveloppe 'user' si elle existe
    Map<String, dynamic> userData;
    if (decoded['user'] is Map<String, dynamic>) {
      userData = decoded['user'] as Map<String, dynamic>;
    } else {
      userData = decoded;
    }

    log('Extracted user data: $userData');

    final User user = User.fromJson(userData);
    log('Updated user: $user');
    await _saveUser(user);
    return user;
  }

  Future<void> logout() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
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

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}
