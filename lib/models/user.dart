import 'dart:developer';

class User {
  const User({
    required this.id,
    required this.name,
    required this.identifier,
    required this.points,
    this.phone = '',
  });

  final String id;
  final String name;
  final String identifier;
  final int points;
  final String phone;

  factory User.fromJson(Map<String, dynamic> json) {
    log('User.fromJson received: $json');

    final User user = User(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      identifier: (json['identifier'] ?? json['email'] ?? '').toString(),
      points: _toInt(json['points']),
      phone: (json['phone'] ?? '').toString(),
    );

    log(
      'User created: id=${user.id}, name=${user.name}, identifier=${user.identifier}, points=${user.points}, phone=${user.phone}',
    );
    return user;
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'identifier': identifier,
      'points': points,
      'phone': phone,
    };
  }

  User copyWith({
    String? id,
    String? name,
    String? identifier,
    int? points,
    String? phone,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      identifier: identifier ?? this.identifier,
      points: points ?? this.points,
      phone: phone ?? this.phone,
    );
  }

  static int _toInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  @override
  String toString() =>
      'User(id=$id, name=$name, identifier=$identifier, points=$points, phone=$phone)';
}
