import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiClient {
  static const _tokenKey = 'customer_access_token';
  static const _configuredBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get _defaultBaseUrl {
    if (kIsWeb) return 'http://127.0.0.1:8000/api';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }
    return 'http://127.0.0.1:8000/api';
  }
  final FlutterSecureStorage _secureStorage;
  late final Dio dio;

  ApiClient({FlutterSecureStorage? secureStorage})
      : _secureStorage = secureStorage ?? const FlutterSecureStorage() {
    dio = Dio(
      BaseOptions(
        baseUrl: _configuredBaseUrl.isNotEmpty
            ? _configuredBaseUrl
            : _defaultBaseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 10),
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await readToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  String resolveMediaUrl(String value) {
    final uri = Uri.tryParse(value);
    if (uri == null) return value;

    final isLocalHost = uri.host == '127.0.0.1' ||
        uri.host == 'localhost' ||
        uri.host == '0.0.0.0';
    if (uri.hasScheme && !isLocalHost) return value;

    final path = uri.path.startsWith('/') ? uri.path : '/${uri.path}';
    return Uri.parse(dio.options.baseUrl)
        .replace(path: path, query: uri.hasQuery ? uri.query : null)
        .toString();
  }

  Future<String?> readToken() => _secureStorage.read(key: _tokenKey);

  Future<void> saveToken(String token) =>
      _secureStorage.write(key: _tokenKey, value: token);

  Future<void> clearToken() => _secureStorage.delete(key: _tokenKey);

  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) {
    return dio.get(path, queryParameters: queryParameters);
  }

  Future<Response<dynamic>> post(
    String path, {
    Map<String, dynamic>? data,
    Options? options,
  }) {
    return dio.post(path, data: data, options: options);
  }

  Future<Response<dynamic>> put(String path, {Map<String, dynamic>? data}) {
    return dio.put(path, data: data);
  }

  Future<Response<dynamic>> patch(String path, {Map<String, dynamic>? data}) {
    return dio.patch(path, data: data);
  }

  Future<Response<dynamic>> delete(String path) => dio.delete(path);
}
