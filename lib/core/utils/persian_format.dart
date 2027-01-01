import 'package:shamsi_date/shamsi_date.dart';

class PersianFormat {
  PersianFormat._();

  static const _digits = '۰۱۲۳۴۵۶۷۸۹';

  // جداکننده هزارگان و تبدیل ارقام برای نمایش فارسی
  static String number(num value) {
    final raw = value.toInt().toString();
    final grouped = raw.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => '٬',
    );

    return grouped.replaceAllMapped(
      RegExp(r'[0-9]'),
      (match) => _digits[int.parse(match[0]!)],
    );
  }

  static String toman(num value) => '${number(value)} تومان';

  // زمان UTC سرور را به ساعت رسمی ایران تبدیل می‌کند.
  static String date(DateTime? value) {
    if (value == null) return 'ثبت نشده';
    final iranTime = value.toUtc().add(const Duration(hours: 3, minutes: 30));
    final jalali = Jalali.fromDateTime(iranTime);
    final formatted = '${jalali.formatter.yyyy}/${jalali.formatter.mm}/${jalali.formatter.dd}';
    return formatted.replaceAllMapped(
      RegExp(r'[0-9]'),
      (match) => _digits[int.parse(match[0]!)],
    );
  }
}
