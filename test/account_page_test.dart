import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:testapp/features/account/presentation/pages/account_page.dart';
import 'package:testapp/features/auth/data/repositories/auth_repository.dart';
import 'package:testapp/features/auth/presentation/cubit/auth_cubit.dart';

class _FakeAuthRepository implements AuthRepositoryContract {
  @override
  Future<void> requestOtp(String phone) async {}

  @override
  Future<Map<String, dynamic>> verifyOtp(String phone, String code) async => {};

  @override
  Future<Map<String, dynamic>?> restoreSession() async => {
        'name': 'کاربر آزمایشی',
        'phone': '09120000000',
        'email': 'test@example.com',
      };

  @override
  Future<void> logout() async {}
}

void main() {
  testWidgets('shows customer profile and account shortcuts', (tester) async {
    final authCubit = AuthCubit(
      _FakeAuthRepository(),
      restoreOnStart: false,
    );
    await authCubit.restoreSession();

    await tester.pumpWidget(
      BlocProvider.value(
        value: authCubit,
        child: const MaterialApp(home: AccountPage()),
      ),
    );

    expect(find.text('حساب کاربری'), findsOneWidget);
    expect(find.text('کاربر آزمایشی'), findsOneWidget);
    expect(find.text('09120000000'), findsOneWidget);
    expect(find.text('نشانی‌های من'), findsOneWidget);
    expect(find.text('سفارش‌های من'), findsOneWidget);
    expect(find.text('درخواست‌های مرجوعی'), findsOneWidget);

    await authCubit.close();
  });
}
