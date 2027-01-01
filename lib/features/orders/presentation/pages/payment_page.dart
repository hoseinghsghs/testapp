import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../core/network/api_client.dart';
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
  bool _loading = true;
  bool _paid = false;
  int _checks = 0;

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
          if (mounted) setState(() => _message = 'ارتباط با درگاه دچار مشکل شد. وضعیت پرداخت را بررسی کنید.');
        },
      ));
    _startPayment();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _startPayment() async {
    try {
      final html = await _repository.initiatePayment(
        widget.orderId,
        'flutter-payment-${widget.orderId}-${DateTime.now().microsecondsSinceEpoch}',
      );
      await _webController.loadHtmlString(html);
      if (mounted) setState(() { _loading = false; _message = 'در صورت نمایش صفحه بانک، پرداخت را تکمیل کنید.'; });
      _startPolling();
    } catch (error) {
      if (mounted) setState(() { _loading = false; _message = 'شروع پرداخت ناموفق بود: $error'; });
    }
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 4), (_) => _checkPayment());
  }

  Future<void> _checkPayment() async {
    if (_paid || !mounted || _checks >= 30) return;
    _checks++;
    try {
      final status = await _repository.getPaymentStatus(widget.orderId);
      final payment = status['payment_status']?.toString();
      if (payment == 'paid') {
        _pollTimer?.cancel();
        if (mounted) setState(() { _paid = true; _message = 'پرداخت با موفقیت تأیید شد.'; });
      } else if (payment == 'failed') {
        _pollTimer?.cancel();
        if (mounted) setState(() => _message = 'پرداخت ناموفق بود. می‌توانید دوباره تلاش کنید.');
      } else if (mounted) {
        setState(() => _message = 'وضعیت پرداخت: در انتظار تأیید بانک');
      }
    } catch (_) {
      if (mounted) setState(() => _message = 'هنوز نتوانستیم وضعیت پرداخت را دریافت کنیم.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('پرداخت سفارش')),
        body: Column(
          children: [
            if (_loading) const LinearProgressIndicator(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                Text(_message, textAlign: TextAlign.center),
                const SizedBox(height: 10),
                Text('شماره سفارش: ${widget.orderId}'),
                if (_paid) const Icon(Icons.check_circle, color: Colors.green, size: 42),
                if (!_paid) TextButton(onPressed: _checkPayment, child: const Text('بررسی دوباره وضعیت پرداخت')),
              ]),
            ),
            Expanded(child: WebViewWidget(controller: _webController)),
          ],
        ),
      ),
    );
  }
}
