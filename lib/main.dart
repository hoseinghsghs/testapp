import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/routing/app_router.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';

import 'package:go_router/go_router.dart';

void main() {
  final authCubit = AuthCubit();

  final appRouter = createAppRouter(authCubit);

  runApp(MyApp(authCubit: authCubit, appRouter: appRouter));
}

class MyApp extends StatelessWidget {
  final GoRouter appRouter;
  final AuthCubit authCubit;

  const MyApp({super.key, required this.authCubit, required this.appRouter});
  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: authCubit,
      child: MaterialApp.router(routerConfig: appRouter),
    );
  }
}
