import 'package:flutter_test/flutter_test.dart';
import 'package:testapp/core/utils/persian_format.dart';

void main() {
  group('PersianFormat', () {
    test('formats numbers with Persian digits and thousands separator', () {
      expect(PersianFormat.number(1250000), '۱٬۲۵۰٬۰۰۰');
    });

    test('formats toman prices', () {
      expect(PersianFormat.toman(89000), '۸۹٬۰۰۰ تومان');
    });
  });
}
