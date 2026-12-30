import 'package:go_router/go_router.dart';

import '../../features/products/presentation/pages/product_page.dart';
import '../../features/products/presentation/pages/product_details_page.dart';
import '../../features/cart/presentation/pages/cart_page.dart';
import 'auth_refresh_notifier.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/cubit/auth_state.dart';
import '../../features/orders/presentation/pages/orders_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';

GoRouter createAppRouter(AuthCubit authCubit) {
  final authNotifier = AuthRefreshNotifier(authCubit.stream);

  return GoRouter(
    refreshListenable: authNotifier,
    redirect: (context, state) {
      final isLoggedIn = authCubit.state.status == AuthStatus.authenticated;

      if (!isLoggedIn && state.matchedLocation == '/orders') {
        return '/login';
      }
      if (isLoggedIn && state.matchedLocation == '/login') {
        return '/';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const ProductPage()),
      GoRoute(
        path: '/cart',
        builder: (context, state) {
          final cid = state.uri.queryParameters['cid'] ?? '';
          return CartPage(cartid: cid);
        },
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),

      GoRoute(path: '/orders', builder: (context, state) => const OrdersPage()),
      GoRoute(
        path: '/details/:pid',
        builder: (context, state) {
          final pid = state.pathParameters['pid']!;
          return ProductDetailsPage(productid: int.parse(pid));
        },
      ),
    ],
  );
}
