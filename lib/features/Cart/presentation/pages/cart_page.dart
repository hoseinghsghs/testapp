import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/persian_format.dart';

import '../cubit/cart_cubit.dart';
import '../cubit/cart_state.dart';

class CartPage extends StatelessWidget {
  final String cartid;
  const CartPage({super.key, required this.cartid});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('سبد خرید')),
        body: BlocBuilder<CartCubit, CartState>(
          builder: (context, state) {
            if (state.isEmpty) return const Center(child: Text('سبد خرید شما خالی است'));
            return Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.items.length,
                    itemBuilder: (context, index) {
                      final item = state.items[index];
                      final variantId = item.variant.id;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          title: Text(item.product.name),
                          subtitle: Text(
                            '${item.variant.name} • ${PersianFormat.toman(item.variant.price)} × ${PersianFormat.number(item.quantity)} = ${PersianFormat.toman(item.totalPrice)}',
                          ),
                          isThreeLine: true,
                          trailing: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove),
                                onPressed: () => context.read<CartCubit>().decreaseQuantity(variantId),
                              ),
                              Text(PersianFormat.number(item.quantity)),
                              IconButton(
                                icon: const Icon(Icons.add),
                                onPressed: () => context.read<CartCubit>().increaseQuantity(variantId),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => context.read<CartCubit>().removeFromCart(variantId),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('مجموع: ${PersianFormat.toman(state.totalPrice)}',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () => context.push('/checkout'),
                          child: const Text('ادامه و ثبت سفارش'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
