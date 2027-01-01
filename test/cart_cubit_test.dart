import 'package:flutter_test/flutter_test.dart';
import 'package:testapp/features/Cart/presentation/cubit/cart_cubit.dart';
import 'package:testapp/features/products/data/models/product.dart';

class MemoryCartStorage implements CartStorage {
  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String value) async {
    this.value = value;
  }

  @override
  Future<void> clear() async {
    value = null;
  }
}

Product sampleProduct() => Product.fromJson({
      'id': 5,
      'name': 'گوشی آزمایشی',
      'slug': 'test-phone',
      'is_active': true,
      'brand': {'name': 'سامسونگ'},
      'variants': [
        {
          'id': 51,
          'name': 'مشکی',
          'price': 12000000,
          'available_quantity': 3,
          'sku': 'PHONE-BLACK',
          'images': [
            {
              'url': 'https://example.com/phone.jpg',
              'is_primary': true,
            },
          ],
        },
      ],
    });

void main() {
  test('restores cart items after a new Cubit is created', () async {
    final storage = MemoryCartStorage();
    final firstCart = CartCubit(storage: storage);

    firstCart.addToCart(sampleProduct());
    firstCart.increaseQuantity(51);
    await firstCart.flush();

    final restoredCart = CartCubit(storage: storage);
    await restoredCart.restore();

    expect(restoredCart.state.items, hasLength(1));
    expect(restoredCart.state.items.first.product.name, 'گوشی آزمایشی');
    expect(restoredCart.state.items.first.variant.sku, 'PHONE-BLACK');
    expect(restoredCart.state.items.first.quantity, 2);
    expect(restoredCart.state.totalPrice, 24000000);

    await firstCart.close();
    await restoredCart.close();
  });

  test('clearing the cart removes its saved copy', () async {
    final storage = MemoryCartStorage();
    final cart = CartCubit(storage: storage);

    cart.addToCart(sampleProduct());
    await cart.flush();
    expect(storage.value, isNotNull);

    cart.clearCart();
    await cart.flush();

    expect(cart.state.isEmpty, isTrue);
    expect(storage.value, isNull);
    await cart.close();
  });

  test('does not increase quantity above available stock', () async {
    final cart = CartCubit(storage: MemoryCartStorage());

    cart.addToCart(sampleProduct());
    cart.increaseQuantity(51);
    cart.increaseQuantity(51);
    cart.increaseQuantity(51);

    expect(cart.state.items.single.quantity, 3);
    await cart.close();
  });
}
