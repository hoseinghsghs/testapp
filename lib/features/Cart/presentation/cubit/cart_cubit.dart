import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../products/data/models/product.dart';
import 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(const CartState());

  void addToCart(Product product, {ProductVariant? variant}) {
    final selected = variant ?? product.defaultVariant;
    if (selected == null || selected.availableQuantity < 1) return;

    final index = state.items.indexWhere(
      (item) => item.variant.id == selected.id,
    );

    if (index == -1) {
      emit(CartState(items: [
        ...state.items,
        CartItem(product: product, variant: selected, quantity: 1),
      ]));
      return;
    }

    final updated = [...state.items];
    final current = updated[index];
    if (current.quantity >= selected.availableQuantity) return;
    updated[index] = current.copyWith(quantity: current.quantity + 1);
    emit(CartState(items: updated));
  }

  void removeFromCart(int variantId) {
    emit(CartState(
      items: state.items.where((item) => item.variant.id != variantId).toList(),
    ));
  }

  void increaseQuantity(int variantId) {
    final updated = state.items.map((item) {
      if (item.variant.id == variantId &&
          item.quantity < item.variant.availableQuantity) {
        return item.copyWith(quantity: item.quantity + 1);
      }
      return item;
    }).toList();
    emit(CartState(items: updated));
  }

  void decreaseQuantity(int variantId) {
    final updated = <CartItem>[];
    for (final item in state.items) {
      if (item.variant.id == variantId) {
        if (item.quantity > 1) updated.add(item.copyWith(quantity: item.quantity - 1));
      } else {
        updated.add(item);
      }
    }
    emit(CartState(items: updated));
  }

  void clearCart() => emit(const CartState());
}
