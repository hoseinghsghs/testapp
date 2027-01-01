import 'dart:async';
import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../products/data/models/product.dart';
import 'cart_state.dart';

abstract interface class CartStorage {
  Future<String?> read();
  Future<void> write(String value);
  Future<void> clear();
}

class SecureCartStorage implements CartStorage {
  static const _key = 'customer_cart_items';
  final FlutterSecureStorage storage;

  const SecureCartStorage({
    this.storage = const FlutterSecureStorage(),
  });

  @override
  Future<String?> read() => storage.read(key: _key);

  @override
  Future<void> write(String value) =>
      storage.write(key: _key, value: value);

  @override
  Future<void> clear() => storage.delete(key: _key);
}

class CartCubit extends Cubit<CartState> {
  final CartStorage _storage;
  Future<void> _pendingSave = Future<void>.value();

  CartCubit({CartStorage? storage})
      : _storage = storage ?? const SecureCartStorage(),
        super(const CartState());

  Future<void> restore() async {
    try {
      final saved = await _storage.read();
      if (saved == null || saved.isEmpty || isClosed) return;

      final rows = jsonDecode(saved);
      if (rows is! List) return;

      final items = rows
          .whereType<Map>()
          .map((row) => CartItem.fromJson(Map<String, dynamic>.from(row)))
          .where((item) => item.quantity > 0)
          .toList();

      if (!isClosed) emit(CartState(items: items));
    } catch (_) {
      await _storage.clear();
    }
  }

  void _persist() {
    final snapshot = jsonEncode(
      state.items.map((item) => item.toJson()).toList(),
    );
    _pendingSave = _pendingSave
        .then((_) => _storage.write(snapshot))
        .catchError((_) {});
  }

  Future<void> flush() => _pendingSave;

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
      _persist();
      return;
    }

    final updated = [...state.items];
    final current = updated[index];
    if (current.quantity >= selected.availableQuantity) return;
    updated[index] = current.copyWith(quantity: current.quantity + 1);
    emit(CartState(items: updated));
    _persist();
  }

  void removeFromCart(int variantId) {
    emit(CartState(
      items: state.items.where((item) => item.variant.id != variantId).toList(),
    ));
    _persist();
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
    _persist();
  }

  void decreaseQuantity(int variantId) {
    final updated = <CartItem>[];
    for (final item in state.items) {
      if (item.variant.id == variantId) {
        if (item.quantity > 1) {
          updated.add(item.copyWith(quantity: item.quantity - 1));
        }
      } else {
        updated.add(item);
      }
    }
    emit(CartState(items: updated));
    _persist();
  }

  void clearCart() {
    emit(const CartState());
    _pendingSave = _pendingSave
        .then((_) => _storage.clear())
        .catchError((_) {});
  }
}
