import 'package:flutter_test/flutter_test.dart';
import 'package:testapp/features/products/data/models/product_brand.dart';

void main() {
  test('parses brand identity from catalog response', () {
    final brand = ProductBrand.fromJson({
      'id': 12,
      'name': 'سامسونگ',
      'slug': 'samsung',
      'logo': 'brands/samsung.png',
    });

    expect(brand.id, 12);
    expect(brand.name, 'سامسونگ');
    expect(brand.slug, 'samsung');
  });
}
