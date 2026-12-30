import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../products/data/models/product.dart';
import 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(const CartState());

  void addToCart(Product product) {
    final index = state.items.indexWhere(
      (item) => item.product.id == product.id,
    );

    if (index == -1) {
      emit(
        CartState(
          items: [
            ...state.items,
            CartItem(product: product, quantity: 1),
          ],
        ),
      );
      return;
    }

    final updatedItems = [...state.items];
    updatedItems[index] = updatedItems[index].copyWith(
      quantity: updatedItems[index].quantity + 1,
    );

    emit(CartState(items: updatedItems));
  }

  void removeFromCart(int productId) {
    emit(
      CartState(
        items: state.items
            .where((item) => item.product.id != productId)
            .toList(),
      ),
    );
  }

  void increaseQuantity(int productId) {
    final updatedItems = state.items.map((item) {
      if (item.product.id == productId) {
        return item.copyWith(quantity: item.quantity + 1);
      }
      return item;
    }).toList();

    emit(CartState(items: updatedItems));
  }

  void decreaseQuantity(int productId) {
    final updatedItems = <CartItem>[];

    for (final item in state.items) {
      if (item.product.id == productId) {
        if (item.quantity > 1) {
          updatedItems.add(item.copyWith(quantity: item.quantity - 1));
        }
      } else {
        updatedItems.add(item);
      }
    }

    emit(CartState(items: updatedItems));
  }

  void clearCart() {
    emit(const CartState());
  }
}
