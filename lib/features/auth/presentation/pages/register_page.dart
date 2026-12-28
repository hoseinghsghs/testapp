import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '/features/auth/presentation/widgets/auth_button.dart';
import '/features/auth/presentation/widgets/auth_text_field.dart';
import '../cubit/auth_cubit.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _isPasswordHidden = true;
  bool _isConfirmPasswordHidden = true;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _register() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    context.read<AuthCubit>().login();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('ساخت حساب کاربری'),
          centerTitle: true,
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 32,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'ثبت‌نام',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'اطلاعات خود را برای ساخت حساب جدید وارد کنید.',
                        textAlign: TextAlign.right,
                        style: TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(height: 32),
                      AuthTextField(
                        controller: _nameController,
                        labelText: 'نام و نام خانوادگی',
                        hintText: 'نام خود را وارد کنید',
                        prefixIcon: Icons.person_outline,
                        keyboardType: TextInputType.name,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'لطفاً نام و نام خانوادگی را وارد کنید';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),
                      AuthTextField(
                        controller: _phoneController,
                        labelText: 'شماره موبایل',
                        hintText: '09123456789',
                        prefixIcon: Icons.phone_android,
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'لطفاً شماره موبایل را وارد کنید';
                          }

                          if (!RegExp(r'^09\d{9}$').hasMatch(value.trim())) {
                            return 'شماره موبایل معتبر نیست';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      AuthTextField(
                        controller: _passwordController,
                        labelText: 'رمز عبور',
                        prefixIcon: Icons.lock_outline,
                        obscureText: _isPasswordHidden,
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              _isPasswordHidden = !_isPasswordHidden;
                            });
                          },
                          icon: Icon(
                            _isPasswordHidden
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'لطفاً رمز عبور را وارد کنید';
                          }

                          if (value.length < 8) {
                            return 'رمز عبور باید حداقل ۸ کاراکتر باشد';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      AuthTextField(
                        controller: _confirmPasswordController,
                        labelText: 'تکرار رمز عبور',
                        prefixIcon: Icons.lock_outline,
                        obscureText: _isConfirmPasswordHidden,
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              _isConfirmPasswordHidden =
                                  !_isConfirmPasswordHidden;
                            });
                          },
                          icon: Icon(
                            _isConfirmPasswordHidden
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'لطفاً تکرار رمز عبور را وارد کنید';
                          }

                          if (value != _passwordController.text) {
                            return 'رمز عبور و تکرار آن یکسان نیستند';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 28),
                      AuthButton(
                        text: 'ایجاد حساب کاربری',
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('اطلاعات ثبت‌نام معتبر هستند'),
                              ),
                            );
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('قبلاً حساب دارید؟'),
                          TextButton(
                            onPressed: () => context.go('/login'),
                            child: const Text('ورود'),
                          ),
                        ],
                      ),
                    ],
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
