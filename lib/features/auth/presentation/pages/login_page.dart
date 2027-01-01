import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/auth_button.dart';
import '../widgets/auth_text_field.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _codeSent = false;

  static const _digits = <String, String>{
    '۰':'0','۱':'1','۲':'2','۳':'3','۴':'4','۵':'5','۶':'6','۷':'7','۸':'8','۹':'9',
    '٠':'0','١':'1','٢':'2','٣':'3','٤':'4','٥':'5','٦':'6','٧':'7','٨':'8','٩':'9',
  };

  String _normalizedPhone(String input) {
    var phone = input.trim().split('').map((char) => _digits[char] ?? char).join();
    phone = phone.replaceAll(RegExp(r'[\s\-()]'), '');
    if (phone.startsWith('+98')) phone = '0${phone.substring(3)}';
    if (phone.startsWith('0098')) phone = '0${phone.substring(4)}';
    if (phone.startsWith('98') && phone.length == 12) phone = '0${phone.substring(2)}';
    return phone;
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _listenToAuth(AuthState state) {
    if (state.status == AuthStatus.otpSent) {
      setState(() {
        _codeSent = true;
        _phoneController.text = state.phone ?? _phoneController.text;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('کد تأیید برای شماره شما ارسال شد.')),
      );
    } else if (state.status == AuthStatus.error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.errorMessage ?? 'خطایی رخ داد.')),
      );
    } else if (state.status == AuthStatus.authenticated) {
      final next = GoRouterState.of(context).uri.queryParameters['next'];\n      context.go(next ?? '/');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) => _listenToAuth(state),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(title: const Text('ورود / ثبت‌نام')),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 35),
                        const Text(
                          'به فروشگاه خوش آمدید',
                          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _codeSent
                              ? 'کد شش رقمی ارسال‌شده را وارد کنید.'
                              : 'برای ورود یا ساخت حساب، شماره موبایل خود را وارد کنید.',
                          style: const TextStyle(color: Colors.black54),
                        ),
                        const SizedBox(height: 30),
                        AuthTextField(
                          controller: _phoneController,
                          labelText: 'شماره موبایل',
                          hintText: '09123456789',
                          prefixIcon: Icons.phone_android,
                          keyboardType: TextInputType.phone,
                          validator: (value) {
                            if (value == null ||
                                !RegExp(r'^09\d{9}$').hasMatch(_normalizedPhone(value))) {
                              return 'شماره موبایل معتبر وارد کنید.';
                            }
                            return null;
                          },
                        ),
                        if (_codeSent) ...[
                          const SizedBox(height: 18),
                          AuthTextField(
                            controller: _codeController,
                            labelText: 'کد تأیید',
                            hintText: 'کد شش رقمی پیامک‌شده',
                            prefixIcon: Icons.lock_outline,
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              final code = (value ?? '').split('').map((c) => _digits[c] ?? c).join();
                              if (!RegExp(r'^\d{6}$').hasMatch(code)) {
                                return 'کد تأیید باید شش رقم باشد.';
                              }
                              return null;
                            },
                          ),
                        ],
                        const SizedBox(height: 25),
                        BlocBuilder<AuthCubit, AuthState>(
                          builder: (context, state) {
                            return AuthButton(
                              isLoading: state.status == AuthStatus.loading,
                              text: _codeSent ? 'تأیید و ورود' : 'دریافت کد تأیید',
                              onPressed: () {
                                if (!(_formKey.currentState?.validate() ?? false)) return;
                                if (_codeSent) {
                                  final code = _codeController.text.split('').map((c) => _digits[c] ?? c).join();
                                  context.read<AuthCubit>().verifyOtp(_normalizedPhone(_phoneController.text), code);
                                } else {
                                  context.read<AuthCubit>().requestOtp(_normalizedPhone(_phoneController.text));
                                }
                              },
                            );
                          },
                        ),
                        if (_codeSent) ...[
                          TextButton(
                            onPressed: () => context.read<AuthCubit>().requestOtp(
                              _normalizedPhone(_phoneController.text),
                            ),
                            child: const Text('ارسال مجدد کد'),
                          ),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _codeSent = false;
                                _codeController.clear();
                              });
                            },
                            child: const Text('تغییر شماره موبایل'),
                          ),
                        ],
                        const SizedBox(height: 12),
                        const Text(
                          'اگر برای اولین بار وارد شوید، حساب کاربری شما پس از تأیید شماره ساخته می‌شود.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 11, color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
