import 'package:flutter_test/flutter_test.dart';
import 'package:testapp/features/products/data/models/product.dart';

void main() {
  group('Product model', () {
    test('parses variants and calculates total available stock', () {
      final product = Product.fromJson({
        'id': 10,
        'name': 'گوشی آزمایشی',
        'slug': 'test-phone',
        'is_active': true,
        'variants': [
          {
            'id': 101,
            'name': 'مشکی',
            'price': 12000000,
            'available_quantity': 0,
          },
          {
            'id': 102,
            'name': 'سفید',
            'price': 12500000,
            'available_quantity': 4,
          },
        ],
      });

      expect(product.id, 10);
      expect(product.isActive, isTrue);
      expect(product.variants, hasLength(2));
      expect(product.price, 12000000);
      expect(product.stock, 4);
      expect(product.defaultVariant?.id, 101);
    });

    test('uses the primary product image when available', () {
      final product = Product.fromJson({
        'id': 11,
        'name': 'محصول تصویری',
        'slug': 'image-product',
        'is_active': true,
        'images': [
          {'url': 'https://example.com/first.jpg', 'is_primary': false},
          {'url': 'https://example.com/main.jpg', 'is_primary': true},
        ],
        'variants': [
          {
            'id': 111,
            'name': 'مدل اصلی',
            'price': 5000,
            'available_quantity': 2,
            'images': [
              {
                'url': 'https://example.com/variant.jpg',
                'is_primary': true,
              },
            ],
          },
        ],
      });

      expect(product.primaryImageUrl, 'https://example.com/main.jpg');
      expect(
        product.defaultVariant?.primaryImageUrl,
        'https://example.com/variant.jpg',
      );
    });

    test('parses brand and category names from catalog resources', () {
      final product = Product.fromJson({
        'id': 13,
        'name': 'گوشی سامسونگ',
        'slug': 'samsung-phone',
        'is_active': true,
        'brand': {'id': 1, 'name': 'سامسونگ', 'slug': 'samsung'},
        'category': {'id': 2, 'name': 'موبایل', 'slug': 'mobile'},
        'variants': [
          {
            'id': 131,
            'name': 'مدل اصلی',
            'price': 9000000,
            'available_quantity': 3,
          },
        ],
      });

      expect(product.brandName, 'سامسونگ');
      expect(product.categoryName, 'موبایل');
    });

    test('supports legacy price and stock when variants are absent', () {
      final product = Product.fromJson({
        'id': 12,
        'name': 'محصول قدیمی',
        'slug': 'legacy-product',
        'is_active': true,
        'price': 7500,
        'available_quantity': 6,
      });

      expect(product.variants, isEmpty);
      expect(product.price, 7500);
      expect(product.stock, 6);
    });
  });
}
