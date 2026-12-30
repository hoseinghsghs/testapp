import 'package:flutter_bloc/flutter_bloc.dart';

import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(const AuthState());

  Future<void> login() async {
    emit(const AuthState(status: AuthStatus.loading));

    await Future.delayed(const Duration(seconds: 2));

    emit(const AuthState(status: AuthStatus.authenticated));
  }

  void logout() {
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }
}
