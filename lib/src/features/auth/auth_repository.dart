import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/json.dart';
import 'auth_models.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(apiProvider)),
);

class AuthRepository {
  AuthRepository(this._api);

  final ApiClient _api;

  Future<bool> hasSession() async {
    final token = await _api.token;
    return token != null && token.isNotEmpty;
  }

  Future<String> login({required String email, required String password}) =>
      _authenticate('/auth/login', {
        'email': email.trim(),
        'password': password,
        'device_name': 'lifetrack-flutter',
      });

  Future<String> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) => _authenticate('/auth/register', {
    'name': name.trim(),
    'email': email.trim(),
    'password': password,
    'password_confirmation': passwordConfirmation,
    'time_zone': 'Asia/Jakarta',
    'device_name': 'lifetrack-flutter',
  });

  Future<String> _authenticate(String path, Map<String, dynamic> body) async {
    final response = await _api.post(path, body);
    final token = response is Map ? response['token'] : null;
    if (token is! String) {
      throw StateError('Respons autentikasi tidak valid.');
    }
    await _api.saveToken(token);
    return token;
  }

  Future<UserProfile> fetchProfile() async {
    final raw = await _api.get('/profile');
    return UserProfile.fromJson(asMap(raw is Map ? (raw['data'] ?? raw) : raw));
  }

  Future<void> updateProfile({required String name}) =>
      _api.patch('/profile', {'name': name.trim()});

  Future<void> logout() async {
    try {
      await _api.post('/auth/logout');
    } catch (_) {}
    await _api.clearToken();
  }

  Future<void> clearToken() => _api.clearToken();
}
