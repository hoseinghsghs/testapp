import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepositoryContract _repository;

  AuthCubit(
    this._repository, {
    bool restoreOnStart = true,
  }) : super(const AuthState()) {
    if (restoreOnStart) unawaited(restoreSession());
  }

  Future<void> restoreSession() async {
    try {
      final user = await _repository.restoreSession();
      if (user == null) {
        emit(const AuthState(status: AuthStatus.unauthenticated));
      } else {
        emit(AuthState(status: AuthStatus.authenticated, user: user));
      }
    } catch (_) {
      emit(const AuthState(status: AuthStatus.unauthenticated));
    }
  }

  Future<void> requestOtp(String phone) async {
    emit(const AuthState(status: AuthStatus.loading));
    try {
      await _repository.requestOtp(phone);
      emit(AuthState(status: AuthStatus.otpSent, phone: phone));
    } on DioException catch (error) {
      emit(AuthState(
        status: AuthStatus.error,
        phone: phone,
        errorMessage: _messageFrom(error),
      ));
    } catch (error) {
      emit(AuthState(
        status: AuthStatus.error,
        phone: phone,
        errorMessage: error.toString(),
      ));
    }
  }

  Future<void> verifyOtp(String phone, String code) async {
    emit(AuthState(status: AuthStatus.loading, phone: phone));
    try {
      final user = await _repository.verifyOtp(phone, code);
      emit(AuthState(status: AuthStatus.authenticated, user: user));
    } on DioException catch (error) {
      emit(AuthState(
        status: AuthStatus.error,
        phone: phone,
        errorMessage: _messageFrom(error),
      ));
    } catch (error) {
      emit(AuthState(
        status: AuthStatus.error,
        phone: phone,
        errorMessage: error.toString(),
      ));
    }
  }

  Future<void> logout() async {
    try {
      await _repository.logout();
    } finally {
      emit(const AuthState(status: AuthStatus.unauthenticated));
    }
  }

  String _messageFrom(DioException error) {
    final data = error.response?.data;
    if (data is Map && data['message'] is String) {
      return data['message'] as String;
    }
    if (error.response?.statusCode == 422 && data is Map) {
      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) return first.first.toString();
      }
    }
    return 'ارتباط با سرور برقرار نشد. دوباره تلاش کنید.';
  }
}
