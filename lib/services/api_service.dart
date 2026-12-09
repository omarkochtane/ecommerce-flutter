import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';
import '../models/user.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

/// Client for the Platzi Fake Store API (https://fakeapi.platzi.com/).
class ApiService {
  static const String baseUrl = 'https://api.escuelajs.co/api/v1';
  static const Map<String, String> _jsonHeaders = {
    'Content-Type': 'application/json',
  };

  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  /// GET /products
  Future<List<Product>> fetchProducts() async {
    final res = await _client.get(Uri.parse('$baseUrl/products'));
    if (res.statusCode != 200) {
      throw ApiException('Failed to load products (${res.statusCode})');
    }
    final data = jsonDecode(res.body) as List<dynamic>;
    return data
        .map((e) => Product.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// POST /auth/login -> returns the access token.
  Future<String> login(String email, String password) async {
    final res = await _client.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: _jsonHeaders,
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (res.statusCode == 200 || res.statusCode == 201) {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return data['access_token'] as String;
    }
    if (res.statusCode == 401) {
      throw ApiException('invalid_credentials');
    }
    throw ApiException('Login failed (${res.statusCode})');
  }

  /// GET /auth/profile with the bearer token.
  Future<User> getProfile(String token) async {
    final res = await _client.get(
      Uri.parse('$baseUrl/auth/profile'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (res.statusCode != 200) {
      throw ApiException('session_expired');
    }
    return User.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  /// POST /users/is-available
  Future<bool> isEmailAvailable(String email) async {
    final res = await _client.post(
      Uri.parse('$baseUrl/users/is-available'),
      headers: _jsonHeaders,
      body: jsonEncode({'email': email}),
    );
    if (res.statusCode == 200 || res.statusCode == 201) {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return data['isAvailable'] == true;
    }
    // If the check itself fails, let the create call decide.
    return true;
  }

  /// POST /users/ -> creates a new user.
  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final res = await _client.post(
      Uri.parse('$baseUrl/users/'),
      headers: _jsonHeaders,
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'avatar': 'https://i.pravatar.cc/300',
      }),
    );
    if (res.statusCode == 200 || res.statusCode == 201) {
      return User.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
    }
    String message = 'Registration failed (${res.statusCode})';
    try {
      final data = jsonDecode(res.body);
      if (data is Map && data['message'] != null) {
        final m = data['message'];
        message = m is List ? m.join('\n') : m.toString();
      }
    } catch (_) {}
    throw ApiException(message);
  }
}
