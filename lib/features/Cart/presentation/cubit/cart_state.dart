import '../../../products/data/models/product.dart';

class CartItem {
  final Product product;
  final ProductVariant variant;
  final int quantity;

  const CartItem({
    required this.product,
    required this.variant,
    required this.quantity,
  });

  int get totalPrice => variant.price * quantity;

  CartItem copyWith({int? quantity}) => CartItem(
        product: product,
        variant: variant,
        quantity: quantity ?? this.quantity,
      );
}

class CartState {
  final List<CartItem> items;

  const CartState({this.items = const []});

  int get totalPrice => items.fold(0, (sum, item) => sum + item.totalPrice);
  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);
  bool get isEmpty => items.isEmpty;
}
