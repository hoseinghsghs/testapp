import 'package:flutter_bloc/flutter_bloc.dart';

import 'auth_state.dart';

class AuthCubit extends Cubit<AuthStatus> {
  AuthCubit() : super(AuthStatus.initial);

  void login() {
    emit(AuthStatus.authenticated);
  }

  void logout() {
    emit(AuthStatus.unauthenticated);
  }
}
