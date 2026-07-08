import 'dart:convert';

import 'package:http/http.dart' as http;

class AdminUser {
  final int id;
  final String username;
  final String firstName;
  final String lastName;
  final String email;

  AdminUser({
    required this.id,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.email,
  });

  String get fullName => '$firstName $lastName';

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    return AdminUser(
      id: json['id'] as int,
      username: json['username'] as String,
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      email: json['email'] as String? ?? '',
    );
  }
}

/// Authenticates the admin against the public https://dummyjson.com/users
/// directory: only a username/password pair that exists in that API is
/// allowed to log in as Admin.
class AdminApiService {
  static const _usersUrl = 'https://dummyjson.com/users?limit=0';

  Future<AdminUser?> login({required String username, required String password}) async {
    final response = await http.get(Uri.parse(_usersUrl));
    if (response.statusCode != 200) {
      throw Exception('Failed to reach admin directory (${response.statusCode})');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final users = (data['users'] as List).cast<Map<String, dynamic>>();

    for (final userJson in users) {
      if (userJson['username'] == username && userJson['password'] == password) {
        return AdminUser.fromJson(userJson);
      }
    }
    return null;
  }
}
