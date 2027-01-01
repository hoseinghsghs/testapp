import 'package:flutter_test/flutter_test.dart';
import 'package:testapp/core/utils/persian_format.dart';

void main() {
  test('formats UTC server timestamps as Persian Jalali dates in Iran time', () {
    final date = DateTime.parse('2021-03-20T20:30:00.000Z');

    expect(PersianFormat.date(date), '۱۴۰۰/۰۱/۰۱');
  });

  test('handles a missing date', () {
    expect(PersianFormat.date(null), 'ثبت نشده');
  });
}
