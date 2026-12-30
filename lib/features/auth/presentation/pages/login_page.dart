import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:testapp/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:testapp/features/auth/presentation/cubit/auth_state.dart';

import '/features/auth/presentation/widgets/auth_text_field.dart';
import '/features/auth/presentation/widgets/auth_button.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final loginController = TextEditingController();
  final passwordController = TextEditingController();
  bool isPasswordHidden = true;
  final _formKey = GlobalKey<FormState>();
  @override
  void dispose() {
    loginController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state.status == AuthStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage ?? 'خطایی رخ داد')),
          );
        }
        if (state.status == AuthStatus.authenticated) {
          context.go('/');
        }
      },

      child: Directionality(
        textDirection: TextDirection.rtl,

        child: Scaffold(
          appBar: AppBar(title: const Text('Login')),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 50),

                  const Text(
                    'خوش آمدید',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'برای ورود به حساب کاربری خود اطلاعات را وارد کنید.',
                  ),

                  const SizedBox(height: 32),
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AuthTextField(
                          controller: loginController,
                          labelText: 'شماره موبایل یا ایمیل',
                          hintText: 'شماره موبایل یا ایمیل خود را وارد کنید',
                          prefixIcon: Icons.person_outline,
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'لطفاً شماره موبایل یا ایمیل را وارد کنید';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),

                        AuthTextField(
                          controller: passwordController,
                          labelText: 'رمز عبور',
                          prefixIcon: Icons.lock_outline,
                          obscureText: isPasswordHidden,
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                isPasswordHidden = !isPasswordHidden;
                              });
                            },
                            icon: Icon(
                              isPasswordHidden
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'رمز عبور الزامی است';
                            }

                            if (value.length < 8) {
                              return 'رمز عبور حداقل باید ۸ کاراکتر باشد';
                            }

                            return null;
                          },
                        ),
                        const SizedBox(height: 28),

                        BlocBuilder<AuthCubit, AuthState>(
                          builder: (context, state) {
                            return Column(
                              children: [
                                AuthButton(
                                  isLoading: state.status.name == 'loading',
                                  text: 'ورود به حساب کاربری',
                                  onPressed: () {
                                    context.read<AuthCubit>().login();
                                    if (_formKey.currentState!.validate()) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'اطلاعات ورود معتبر هستند',
                                              ),
                                            ),
                                          );
                                    }
                                  },
                                ),
                              ],
                            );
                          },
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('حساب کاربری ندارید؟'),
                      TextButton(
                        onPressed: () {
                          context.push('/register');
                        },
                        child: const Text('ثبت‌نام کنید'),
                      ),
                    ],
                  ),
                  // فیلدهای ورود را اینجا اضافه می‌کنیم
                ],
              ),
            ),
          ),
        ),
      ), // کد فعلی build را اینجا نگه دار
    ); // کد فعلی build را اینجا نگه دار
  }
}
