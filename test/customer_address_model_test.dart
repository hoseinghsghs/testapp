import 'package:flutter_test/flutter_test.dart';
import 'package:testapp/features/account/data/models/customer_address.dart';

void main() {
  test('parses address title and default flag from API response', () {
    final address = CustomerAddress.fromJson({
      'id': 12,
      'title': 'خانه',
      'recipient_name': 'مشتری آزمایشی',
      'phone': '09120000000',
      'province': 'اصفهان',
      'city': 'اصفهان',
      'address_line': 'خیابان نمونه',
      'postal_code': '1234567890',
      'is_default': 1,
    });

    expect(address.id, 12);
    expect(address.title, 'خانه');
    expect(address.isDefault, isTrue);
    expect(address.city, 'اصفهان');
    expect(address.postalCode, '1234567890');
  });
}
