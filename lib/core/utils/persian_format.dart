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
}
