import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../../data/models/product.dart';
import '../cubit/product_cubit.dart';
import '../cubit/product_state.dart';

class ProductDetailsPage extends StatelessWidget {
  final int productid;

  const ProductDetailsPage({super.key, required this.productid});

  Product? _findProduct(List<Product> products) {
    for (final product in products) {
      if (product.id == productid) {
        return product;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('جزئیات محصول')),
      body: BlocBuilder<ProductCubit, ProductState>(
        builder: (context, state) {
          final product = _findProduct(state.products);

          if (product == null) {
            return const Center(child: Text('محصول یافت نشد'));
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text('شناسه محصول: ${product.id}'),
                const SizedBox(height: 8),
                Text('قیمت: ${product.price} تومان'),
                const SizedBox(height: 8),
                Text('موجودی: ${product.stock} عدد'),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    context.read<CartCubit>().addToCart(product);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('«${product.name}» به سبد خرید اضافه شد'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text('افزودن به سبد خرید'),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => context.push('/cart?cid=1'),
                  child: const Text('مشاهده سبد خرید'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
