import 'package:go_router/go_router.dart';
import '../../features/products/presentation/pages/product_page.dart';
import '../../features/products/presentation/pages/product_details_page.dart';
import '../../features/Cart/presentation/pages/cart_page.dart';
import '../../features/Cart/presentation/pages/checkout_page.dart';
import '../../features/orders/presentation/pages/payment_page.dart';
import '../../features/orders/presentation/pages/order_details_page.dart';
import '../../features/orders/presentation/pages/return_request_page.dart';
import '../../features/orders/presentation/pages/returns_page.dart';
import 'auth_refresh_notifier.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/cubit/auth_state.dart';
import '../../features/orders/presentation/pages/orders_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/account/presentation/pages/addresses_page.dart';
import '../../features/account/presentation/pages/account_page.dart';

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
      final path = state.matchedLocation;
      final needsLogin = path == '/account' ||
          path == '/orders' ||
          path.startsWith('/orders/') ||
          path == '/checkout' ||
          path == '/addresses' ||
          path.startsWith('/payment/') ||
          path == '/returns' ||
          path.startsWith('/returns/');
      if (!isLoggedIn && needsLogin) {
        return '/login?next=${Uri.encodeComponent(state.uri.toString())}';
      }
      if (isLoggedIn && (path == '/login' || path == '/register')) {
        return '/account';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const ProductPage()),
      GoRoute(
        path: '/cart',
        builder: (context, state) =>
            CartPage(cartid: state.uri.queryParameters['cid'] ?? ''),
      ),
      GoRoute(path: '/checkout', builder: (context, state) => const CheckoutPage()),
      GoRoute(path: '/account', builder: (context, state) => const AccountPage()),
      GoRoute(path: '/addresses', builder: (context, state) => const AddressesPage()),
      GoRoute(
        path: '/payment/:orderId',
        builder: (context, state) =>
            PaymentPage(orderId: int.parse(state.pathParameters['orderId']!)),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      GoRoute(path: '/register', redirect: (context, state) => '/login'),
      GoRoute(path: '/orders', builder: (context, state) => const OrdersPage()),
      GoRoute(
        path: '/orders/:orderId',
        builder: (context, state) =>
            OrderDetailsPage(orderId: int.parse(state.pathParameters['orderId']!)),
      ),
      GoRoute(path: '/returns', builder: (context, state) => const ReturnsPage()),
      GoRoute(
        path: '/orders/:orderId/return',
        builder: (context, state) =>
            ReturnRequestPage(orderId: int.parse(state.pathParameters['orderId']!)),
      ),
      GoRoute(
        path: '/returns/:returnId',
        builder: (context, state) =>
            ReturnDetailsPage(returnId: int.parse(state.pathParameters['returnId']!)),
      ),
      GoRoute(
        path: '/details/:pid',
        builder: (context, state) =>
            ProductDetailsPage(productid: int.parse(state.pathParameters['pid']!)),
      ),
    ],
  );
}
