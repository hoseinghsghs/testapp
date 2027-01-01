import 'package:flutter_test/flutter_test.dart';
import 'package:testapp/features/products/data/models/product_category.dart';

void main() {
  test('parses parent and child catalog categories', () {
    final category = ProductCategory.fromJson({
      'id': 1,
      'name': 'موبایل',
      'slug': 'mobile',
      'children': [
        {'id': 2, 'name': 'گوشی هوشمند', 'slug': 'smartphones'},
      ],
    });

    expect(category.id, 1);
    expect(category.name, 'موبایل');
    expect(category.children, hasLength(1));
    expect(category.children.first.id, 2);
    expect(category.children.first.slug, 'smartphones');
  });
}
