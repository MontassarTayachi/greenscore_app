import 'dart:developer';
import 'package:greenscore_app/models/user.dart';

class AuthResponse {
  const AuthResponse({required this.token, required this.user});

  final String token;
  final User user;

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    log('AuthResponse.fromJson received: $json');

    // Extraire le token
    final String token = (json['token'] ?? '').toString();

    // Extraire l'utilisateur - gérer les deux formats possibles
    Map<String, dynamic> userData;
    if (json['user'] is Map<String, dynamic>) {
      // Format avec enveloppe 'user'
      userData = json['user'] as Map<String, dynamic>;
    } else if (json['_id'] != null || json['name'] != null) {
      // Format où les données utilisateur sont au top-level
      userData = json;
    } else {
      userData = <String, dynamic>{};
    }

    log('Parsed user data: $userData');

    return AuthResponse(token: token, user: User.fromJson(userData));
  }
}
