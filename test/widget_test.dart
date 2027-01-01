import 'package:flutter_test/flutter_test.dart';
import 'package:testapp/features/products/data/models/product.dart';

void main() {
  group('Product.fromJson', () {
    test('maps legacy API fields for backwards compatibility', () {
      final product = Product.fromJson({
        'id': 12,
        'name': 'Test Product',
        'slug': 'test-product',
        'price': 250000,
        'stock': 8,
        'is_active': true,
      });

      expect(product.id, 12);
      expect(product.name, 'Test Product');
      expect(product.slug, 'test-product');
      expect(product.price, 250000);
      expect(product.stock, 8);
      expect(product.isActive, isTrue);
      expect(product.defaultVariant, isNull);
    });

    test('prefers variant prices and stock when variants are available', () {
      final product = Product.fromJson({
        'id': 14,
        'name': 'Variant Product',
        'slug': 'variant-product',
        'price': 100,
        'stock': 2,
        'is_active': true,
        'variants': [
          {'id': 31, 'name': 'آبی', 'price': 250000, 'available_quantity': 5},
          {'id': 32, 'name': 'قرمز', 'price': 270000, 'available_quantity': 3},
        ],
      });

      expect(product.price, 250000);
      expect(product.stock, 8);
      expect(product.defaultVariant?.id, 31);
    });

    test('maps an inactive product', () {
      final product = Product.fromJson({
        'id': 13,
        'name': 'Inactive Product',
        'slug': 'inactive-product',
        'price': 100,
        'stock': 0,
        'is_active': false,
      });

      expect(product.isActive, isFalse);
      expect(product.stock, 0);
    });
  });
}
