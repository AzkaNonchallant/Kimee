import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final apiProvider = Provider<ApiClient>((ref) => ApiClient());

class ApiClient {
  ApiClient() {
    const override = String.fromEnvironment('API_BASE_URL');
    final baseUrl = override.isNotEmpty
        ? override
        : defaultTargetPlatform == TargetPlatform.android
        ? 'http://10.0.2.2:8000/api/v1'
        : 'http://127.0.0.1:8000/api/v1';
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        headers: const {'Accept': 'application/json'},
      ),
    );
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.read(key: _tokenKey);
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  static const _tokenKey = 'lifetrack_access_token';
  static const _storage = FlutterSecureStorage();
  late final Dio _dio;

  Future<String?> get token => _storage.read(key: _tokenKey);

  Future<void> saveToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  Future<void> clearToken() => _storage.delete(key: _tokenKey);

  Future<dynamic> get(String path, [Map<String, dynamic>? query]) async {
    final response = await _dio.get<dynamic>(path, queryParameters: query);
    return response.data;
  }

  Future<dynamic> post(
    String path, [
    Map<String, dynamic>? body,
    Map<String, dynamic>? headers,
  ]) async {
    final response = await _dio.post<dynamic>(
      path,
      data: body,
      options: Options(headers: headers),
    );
    return response.data;
  }

  Future<dynamic> patch(String path, [Map<String, dynamic>? body]) async {
    final response = await _dio.patch<dynamic>(path, data: body);
    return response.data;
  }

  String errorMessage(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map) {
        final errors = data['errors'];
        if (errors is Map && errors.isNotEmpty) {
          final messages = errors.values.expand(
            (value) => value is List ? value : [value],
          );
          return messages.join('\n');
        }
        if (data['message'] is String) return data['message'] as String;
      }
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.connectionError) {
        return 'Tidak dapat terhubung ke server. Periksa koneksi dan alamat API.';
      }
    }
    return 'Terjadi kesalahan. Silakan coba lagi.';
  }
}
