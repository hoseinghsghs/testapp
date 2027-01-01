import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/persian_format.dart';
import '../../../account/data/repositories/customer_account_repository.dart';

class PaymentPage extends StatefulWidget {
  final int orderId;
  const PaymentPage({super.key, required this.orderId});
  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  late final CustomerAccountRepository _repository;
  late final WebViewController _webController;
  Timer? _pollTimer;
  String _message = 'در حال آماده‌سازی درگاه پرداخت...';
  bool _loading = true, _paid = false, _failed = false, _checking = false;
  int _checks = 0;
  int? _orderTotal;

  @override
  void initState() {
    super.initState();
    _repository = CustomerAccountRepository(context.read<ApiClient>());
    _webController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onNavigationRequest: (request) {
          final uri = Uri.tryParse(request.url);
          if (uri != null && uri.path.startsWith('/checkout/complete/')) {
            _checkPayment();
            return NavigationDecision.prevent;
          }
          return NavigationDecision.navigate;
        },
        onPageStarted: (_) {
          if (mounted) setState(() => _message = 'در حال ارتباط با بانک...');
        },
        onWebResourceError: (_) {
          if (mounted) setState(() => _message = 'ارتباط با درگاه دچار مشکل شد. نتیجه پرداخت را از سرور بررسی کنید.');
        },
      ));
    _preparePayment();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _preparePayment() async {
    try {
      final order = await _repository.getOrder(widget.orderId);
      if (mounted) setState(() => _orderTotal = order.total);
    } catch (_) {
      // نمایش مبلغ اختیاری است؛ بررسی وضعیت پرداخت همچنان ادامه پیدا می‌کند.
    }

    try {
      final status = await _repository.getPaymentStatus(widget.orderId);
      if (status['payment_status']?.toString() == 'paid') {
        await _repository.clearPaymentIdempotencyKey(widget.orderId);
        if (mounted) {
          setState(() {
            _loading = false;
            _paid = true;
            _message = 'پرداخت قبلاً با موفقیت تأیید شده است.';
          });
        }
        return;
      }
      if (status['payment_status']?.toString() == 'failed') {
        await _repository.clearPaymentIdempotencyKey(widget.orderId);
      }
    } catch (_) {
      // در صورت اختلال موقت، درخواست پرداخت با همان کلید ذخیره‌شده ادامه می‌یابد.
    }
    if (mounted) await _startPayment();
  }

  Future<void> _startPayment() async {
    if (_loading && _checks > 0) return;
    setState(() { _loading = true; _failed = false; _message = 'در حال ایجاد درخواست پرداخت...'; });
    _pollTimer?.cancel();
    try {
      final key = await _repository.paymentIdempotencyKey(widget.orderId);
      final html = await _repository.initiatePayment(widget.orderId, key);
      await _webController.loadHtmlString(html);
      if (!mounted) return;
      setState(() { _loading = false; _message = 'پرداخت را در صفحه بانک تکمیل کنید. پس از بازگشت، نتیجه از سرور بررسی می‌شود.'; });
      _checks = 0;
      _startPolling();
    } catch (_) {
      if (mounted) setState(() { _loading = false; _failed = true; _message = 'شروع پرداخت ممکن نشد. اتصال را بررسی و دوباره تلاش کنید.'; });
    }
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) => _checkPayment());
  }

  Future<void> _checkPayment() async {
    if (_paid || _checking || !mounted) return;
    if (_checks >= 60) {
      _pollTimer?.cancel();
      setState(() => _message = 'هنوز نتیجه قطعی دریافت نشده است. می‌توانید دوباره وضعیت را بررسی کنید.');
      return;
    }
    _checking = true;
    _checks++;
    try {
      final status = await _repository.getPaymentStatus(widget.orderId);
      final payment = status['payment_status']?.toString();
      if (payment == 'paid') {
        await _repository.clearPaymentIdempotencyKey(widget.orderId);
        _pollTimer?.cancel();
        if (mounted) setState(() { _paid = true; _failed = false; _message = 'پرداخت با موفقیت تأیید شد.'; });
      } else if (payment == 'failed') {
        await _repository.clearPaymentIdempotencyKey(widget.orderId);
        _pollTimer?.cancel();
        if (mounted) setState(() { _failed = true; _message = 'پرداخت ناموفق بود. در صورت تمایل دوباره تلاش کنید.'; });
      } else if (mounted) {
        setState(() => _message = 'وضعیت پرداخت: در انتظار تأیید بانک');
      }
    } catch (_) {
      if (mounted) setState(() => _message = 'دریافت وضعیت پرداخت با مشکل مواجه شد؛ هنوز نتیجه قطعی نداریم.');
    } finally {
      _checking = false;
    }
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: const Text('پرداخت سفارش')),
      body: Column(children: [
        if (_loading) const LinearProgressIndicator(),
        Padding(padding: const EdgeInsets.all(16), child: Column(children: [
          Text(_message, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text('شماره سفارش: ${PersianFormat.number(widget.orderId)}'),
          if (_orderTotal != null) ...[
            const SizedBox(height: 8),
            Text(
              'مبلغ قابل پرداخت: ${PersianFormat.toman(_orderTotal!)}',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
          if (_paid) const Icon(Icons.check_circle, color: Colors.green, size: 44),
          if (!_paid) Wrap(alignment: WrapAlignment.center, children: [
            TextButton(onPressed: _checkPayment, child: const Text('بررسی وضعیت پرداخت')),
            if (_failed) TextButton(onPressed: _startPayment, child: const Text('تلاش مجدد برای پرداخت')),
          ]),
          if (_paid) FilledButton(onPressed: () => context.go('/orders/${widget.orderId}'), child: const Text('مشاهده سفارش')),
        ])),
        Expanded(child: WebViewWidget(controller: _webController)),
      ]),
    ),
  );
}
