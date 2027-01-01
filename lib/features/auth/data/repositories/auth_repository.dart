import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';

abstract interface class AuthRepositoryContract {
  Future<void> requestOtp(String phone);
  Future<Map<String, dynamic>> verifyOtp(String phone, String code);
  Future<Map<String, dynamic>?> restoreSession();
  Future<void> logout();
}

class AuthRepository implements AuthRepositoryContract {
  final ApiClient _api;

  AuthRepository(this._api);

  @override
  Future<void> requestOtp(String phone) async {
    await _api.post('/auth/otp/request', data: {'phone': phone});
  }

  @override
  Future<Map<String, dynamic>> verifyOtp(String phone, String code) async {
    final response = await _api.post(
      '/auth/otp/verify',
      data: {'phone': phone, 'code': code},
    );
    final data = Map<String, dynamic>.from(response.data['data'] as Map);
    final token = data['token'] as String?;
    if (token == null || token.isEmpty) {
      throw const FormatException('پاسخ ورود فاقد توکن معتبر است.');
    }
    await _api.saveToken(token);
    return Map<String, dynamic>.from(data['user'] as Map);
  }

  @override
  Future<Map<String, dynamic>?> restoreSession() async {
    final token = await _api.readToken();
    if (token == null || token.isEmpty) return null;

    try {
      final response = await _api.get('/user');
      return Map<String, dynamic>.from(response.data as Map);
    } on DioException {
      await _api.clearToken();
      rethrow;
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _api.post('/logout');
    } finally {
      await _api.clearToken();
    }
  }
}
