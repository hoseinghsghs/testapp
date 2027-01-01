import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../Cart/presentation/cubit/cart_cubit.dart';
import '../cubit/product_cubit.dart';
import '../cubit/product_state.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';

class ProductPage extends StatefulWidget {
  const ProductPage({super.key});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  @override
  void initState() {
    super.initState();
    context.read<ProductCubit>().fetchProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('فروشگاه من'),
        centerTitle: true,
        toolbarHeight: 65,
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart), // Oops typo: Iicons -> Icons
            onPressed: () => context.push('/cart?cid=1'),
          ),
          BlocBuilder<AuthCubit, AuthState>(
            builder: (context, authState) {
              final isAuthenticated = authState.status == AuthStatus.authenticated;
              final isRestoring = authState.status == AuthStatus.initial ||
                  authState.status == AuthStatus.loading;
              return IconButton(
                tooltip: isAuthenticated ? 'حساب کاربری' : 'ورود',
                onPressed: isRestoring
                    ? null
                    : () => context.push(isAuthenticated ? '/orders' : '/login'),
                icon: Icon(isAuthenticated ? Icons.person_outline : Icons.login),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<ProductCubit, ProductState>(
        builder: (context, state) {
          if (state.status == ProductStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == ProductStatus.error) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.errorMessage ?? 'خطایی رخ داده است'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () =>
                        context.read<ProductCubit>().fetchProducts(),
                    child: const Text('تلاش مجدد'),
                  ),
                ],
              ),
            );
          }

          if (state.products.isEmpty) {
            return const Center(child: Text('محصولی یافت نشد'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: state.products.length,
            itemBuilder: (context, index) {
              final product = state.products[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const Icon(Icons.shopping_bag),
                  title: Text(product.name),
                  subtitle: Text(
                    '${product.price} تومان • موجودی: ${product.stock}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.add_shopping_cart),
                    onPressed: () {
                      context.read<CartCubit>().addToCart(product);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '«${product.name}» به سبد خرید اضافه شد',
                          ),
                        ),
                      );
                    },
                  ),
                  onTap: () => context.push('/details/${product.id}'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
