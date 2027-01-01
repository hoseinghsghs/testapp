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

  Map<String, dynamic> toJson() => {
        'product': {
          'id': product.id,
          'name': product.name,
          'slug': product.slug,
          'description': product.description,
          'is_active': product.isActive,
          'brand': product.brandName == null
              ? null
              : {'name': product.brandName},
          'category': product.categoryName == null
              ? null
              : {'name': product.categoryName},
          'images': product.images
              .map((image) => {
                    'url': image.url,
                    'alt_text': image.altText,
                    'is_primary': image.isPrimary,
                  })
              .toList(),
          'variants': [
            {
              'id': variant.id,
              'name': variant.name,
              'price': variant.price,
              'available_quantity': variant.availableQuantity,
              'sku': variant.sku,
              'images': variant.images
                  .map((image) => {
                        'url': image.url,
                        'alt_text': image.altText,
                        'is_primary': image.isPrimary,
                      })
                  .toList(),
            },
          ],
        },
        'variant_id': variant.id,
        'quantity': quantity,
      };

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final product = Product.fromJson(
      Map<String, dynamic>.from(json['product'] as Map),
    );
    final variantId = (json['variant_id'] as num).toInt();
    final variant = product.variants.firstWhere(
      (item) => item.id == variantId,
    );

    return CartItem(
      product: product,
      variant: variant,
      quantity: (json['quantity'] as num).toInt(),
    );
  }
}

class CartState {
  final List<CartItem> items;

  const CartState({this.items = const []});

  int get totalPrice => items.fold(0, (sum, item) => sum + item.totalPrice);
  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);
  bool get isEmpty => items.isEmpty;
}
