import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/network/api_client.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/repositories/auth_repository.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/Cart/presentation/cubit/cart_cubit.dart';
import 'features/products/data/repositories/product_repository.dart';
import 'features/products/presentation/cubit/product_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final apiClient = ApiClient();
  final authCubit = AuthCubit(AuthRepository(apiClient));
  final cartCubit = CartCubit();
  await cartCubit.restore();
  final productCubit = ProductCubit(ProductRepository(apiClient));
  final appRouter = createAppRouter(authCubit);

  runApp(MyApp(
    apiClient: apiClient,
    authCubit: authCubit,
    cartCubit: cartCubit,
    productCubit: productCubit,
    appRouter: appRouter,
  ));
}

class MyApp extends StatelessWidget {
  final ApiClient apiClient;
  final GoRouter appRouter;
  final AuthCubit authCubit;
  final CartCubit cartCubit;
  final ProductCubit productCubit;

  const MyApp({
    super.key,
    required this.apiClient,
    required this.authCubit,
    required this.cartCubit,
    required this.productCubit,
    required this.appRouter,
  });

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: apiClient,
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: authCubit),
          BlocProvider.value(value: cartCubit),
          BlocProvider.value(value: productCubit),
        ],
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          locale: const Locale('fa', 'IR'),
          supportedLocales: const [Locale('fa', 'IR'), Locale('en', 'US')],
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.system,
          builder: (context, child) => Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          ),
          routerConfig: appRouter,
        ),
      ),
    );
  }
}
