# راه‌اندازی و انتشار اپلیکیشن Flutter

## پیش‌نیازها

- Flutter SDK روی کانال stable
- Android Studio و Android SDK برای ساخت Android
- Xcode برای ساخت iOS (روی macOS)
- دسترسی به API پروژه Laravel

## نصب و اجرای توسعه

```bash
flutter pub get
flutter analyze
flutter test
```

برای اجرای اپ روی Android Emulator، ابتدا API لاراول را روی سیستم میزبان اجرا کنید:

```bash
php artisan serve --host=0.0.0.0 --port=8000
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api
```

در Android Emulator، آدرس 10.0.2.2 به سیستم میزبان اشاره می‌کند؛ 127.0.0.1 داخل خود شبیه‌ساز است. برای گوشی فیزیکی، IP محلی سیستم میزبان را جایگزین کنید و مطمئن شوید هر دو دستگاه در یک شبکه هستند.

برای وب یا دسکتاپ می‌توانید آدرس API را متناسب با محیط اجرا تنظیم کنید:

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8000/api
```

## ساخت نسخه‌ها

نسخه آزمایشی Android:

```bash
flutter build apk --debug --dart-define=API_BASE_URL=http://10.0.2.2:8000/api
```

نسخه انتشار Android:

```bash
flutter build appbundle --release --dart-define=API_BASE_URL=https://api.example.com/api
```

نسخه انتشار iOS:

```bash
flutter build ipa --release --dart-define=API_BASE_URL=https://api.example.com/api
```

آدرس production باید HTTPS باشد. مقدار API_BASE_URL محرمانه نیست؛ کلیدهای پیامک و درگاه فقط در تنظیمات امن backend نگهداری می‌شوند و نباید داخل اپ قرار بگیرند.

## امنیت و داده‌های محلی

- توکن ورود و سبد خرید با flutter_secure_storage نگهداری می‌شوند.
- کلید idempotency ثبت سفارش و پرداخت نیز به‌صورت امن نگهداری می‌شود تا تلاش مجدد پس از قطع ارتباط، سفارش یا پرداخت تکراری نسازد.
- قیمت، موجودی، هزینه ارسال و مبلغ نهایی در سرور محاسبه و اعتبارسنجی می‌شوند؛ داده‌های نمایشی اپ منبع قابل اعتماد قیمت نیستند.
- در نسخه انتشار، فقط API با HTTPS قابل استفاده باشد و تنظیمات گواهی TLS سرور معتبر باشد.

## کنترل کیفیت

GitHub Actions مراحل زیر را اجرا می‌کند:
- دریافت وابستگی‌ها
- flutter analyze
- flutter test
- ساخت Android debug APK

پیش از انتشار باید شناسه نمونه `com.example.testapp` را به شناسه اختصاصی و تحت مالکیت خودتان تغییر دهید. ساخت موفق debug به معنی آماده بودن امضای نسخه انتشار یا تأیید فروشگاه‌های اپلیکیشن نیست؛ برای انتشار باید کلید امضای Android، تنظیمات iOS، آیکون‌ها، سیاست حریم خصوصی و حساب‌های توسعه‌دهنده نیز تکمیل شوند.
