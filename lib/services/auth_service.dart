import 'package:flutter/foundation.dart';

import 'api_client.dart';
import 'token_store.dart';

class AuthService extends ChangeNotifier {
  AuthService(this._api, this._store) {
    _api.onSessionExpired = logout;
  }

  final ApiClient _api;
  final TokenStore _store;

  bool get isLoggedIn => _api.token != null;

  Future<void> restore() async {
    try {
      _api.token = await _store.read();
    } catch (e) {
      debugPrint('Could not read the saved login: $e');
    }
  }

  Future<void> login(String email, String password) =>
      _authenticate('/auth/login', {'email': email, 'password': password});

  Future<void> register({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) => _authenticate('/auth/register', {
    'name': name,
    'phone': phone,
    'email': email,
    'password': password,
  });

  Future<void> logout() => _setToken(null);

  Future<void> _authenticate(String path, Map<String, String> body) async {
    final data = await _api.send('POST', path, body);
    await _setToken(data['token']);
  }

  Future<void> _setToken(String? token) async {
    _api.token = token;
    notifyListeners();
    try {
      await _store.write(token);
    } catch (e) {
      debugPrint('Could not save the login: $e');
    }
  }
}
