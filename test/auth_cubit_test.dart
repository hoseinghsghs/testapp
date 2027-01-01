import 'package:flutter_test/flutter_test.dart';
import 'package:testapp/features/auth/data/repositories/auth_repository.dart';
import 'package:testapp/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:testapp/features/auth/presentation/cubit/auth_state.dart';

class FakeAuthRepository implements AuthRepositoryContract {
  String? requestedPhone;
  String? verifiedCode;

  @override
  Future<void> requestOtp(String phone) async {
    requestedPhone = phone;
  }

  @override
  Future<Map<String, dynamic>> verifyOtp(String phone, String code) async {
    verifiedCode = code;
    return {'id': 7, 'phone': phone, 'name': 'Customer'};
  }

  @override
  Future<Map<String, dynamic>?> restoreSession() async => null;

  @override
  Future<void> logout() async {}
}

void main() {
  test('requesting an OTP moves the cubit to otpSent', () async {
    final repository = FakeAuthRepository();
    final cubit = AuthCubit(repository, restoreOnStart: false);

    await cubit.requestOtp('09120000000');

    expect(repository.requestedPhone, '09120000000');
    expect(cubit.state.status, AuthStatus.otpSent);
    expect(cubit.state.phone, '09120000000');
    await cubit.close();
  });

  test('verifying an OTP authenticates the customer', () async {
    final repository = FakeAuthRepository();
    final cubit = AuthCubit(repository, restoreOnStart: false);

    await cubit.verifyOtp('09120000000', '123456');

    expect(repository.verifiedCode, '123456');
    expect(cubit.state.status, AuthStatus.authenticated);
    expect(cubit.state.user?['id'], 7);
    await cubit.close();
  });
}
