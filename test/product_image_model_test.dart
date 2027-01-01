import 'package:flutter_test/flutter_test.dart';
import 'package:testapp/features/products/data/models/product.dart';

void main() {
  group('Product.fromJson', () {
    test('reads catalog price, stock and primary image from API response', () {
      final product = Product.fromJson({
        'id': 12,
        'name': 'کفش ورزشی',
        'slug': 'sports-shoe',
        'is_active': true,
        'price': {'min': 1250000, 'max': 1500000, 'currency': 'TOMAN'},
        'available_quantity': 7,
        'images': [
          {
            'id': 3,
            'url': 'https://example.com/product.jpg',
            'is_primary': true,
          },
        ],
        'variants': [
          {
            'id': 21,
            'name': 'مشکی',
            'price': 1250000,
            'available_quantity': 7,
            'images': [],
          },
        ],
      });

      expect(product.price, 1250000);
      expect(product.stock, 7);
      expect(product.primaryImageUrl, 'https://example.com/product.jpg');
    });

    test('uses the selected variant image when product image is absent', () {
      final product = Product.fromJson({
        'id': 13,
        'name': 'کیف',
        'slug': 'bag',
        'is_active': true,
        'price': {'min': 800000, 'max': 800000, 'currency': 'TOMAN'},
        'available_quantity': 2,
        'images': [],
        'variants': [
          {
            'id': 22,
            'name': 'قهوه‌ای',
            'price': 800000,
            'available_quantity': 2,
            'images': [
              {
                'id': 4,
                'url': 'https://example.com/variant.jpg',
                'is_primary': true,
              },
            ],
          },
        ],
      });

      expect(product.primaryImageUrl, 'https://example.com/variant.jpg');
    });
  });
}
