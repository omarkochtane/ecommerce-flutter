import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';
import '../services/api_service.dart';

/// Login / register / logout through the Platzi API. The token is kept on the
/// device so the user stays signed in between launches.
class AuthProvider extends ChangeNotifier {
  static const _tokenKey = 'access_token';

  final ApiService _api;
  AuthProvider(this._api);

  String? _token;
  User? _user;
  bool _loading = false;

  User? get user => _user;
  String? get token => _token;
  bool get isAuthenticated => _user != null;
  bool get isLoading => _loading;

  /// Restores a saved session at startup.
  Future<void> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_tokenKey);
    if (saved == null) return;
    try {
      _user = await _api.getProfile(saved);
      _token = saved;
    } catch (_) {
      await prefs.remove(_tokenKey);
    }
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    _setLoading(true);
    try {
      final token = await _api.login(email.trim(), password);
      final user = await _api.getProfile(token);
      _token = token;
      _user = user;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> register(String name, String email, String password) async {
    _setLoading(true);
    try {
      final available = await _api.isEmailAvailable(email.trim());
      if (!available) throw ApiException('email_taken');
      await _api.register(name: name.trim(), email: email.trim(), password: password);
    } finally {
      _setLoading(false);
    }
    // Sign the new user in straight away.
    await login(email, password);
  }

  Future<void> logout() async {
    _token = null;
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    notifyListeners();
  }

  void _setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }
}
