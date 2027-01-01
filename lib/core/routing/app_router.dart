import 'package:go_router/go_router.dart';

import '../../features/products/presentation/pages/product_page.dart';
import '../../features/products/presentation/pages/product_details_page.dart';
import '../../features/Cart/presentation/pages/cart_page.dart';
import 'auth_refresh_notifier.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/cubit/auth_state.dart';
import '../../features/orders/presentation/pages/orders_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';

GoRouter createAppRouter(AuthCubit authCubit) {
  final authNotifier = AuthRefreshNotifier(authCubit.stream);

  return GoRouter(
    refreshListenable: authNotifier,
    redirect: (context, state) {
      final authState = authCubit.state;
      if (authState.status == AuthStatus.initial ||
          authState.status == AuthStatus.loading) {
        return null;
      }

      final isLoggedIn = authState.status == AuthStatus.authenticated;
      final needsLogin = state.matchedLocation == '/orders';

      if (!isLoggedIn && needsLogin) return '/login';
      if (isLoggedIn &&
          (state.matchedLocation == '/login' ||
              state.matchedLocation == '/register')) {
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
        redirect: (context, state) => '/login',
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
