import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/persian_format.dart';
import '../../../../core/network/api_client.dart';
import '../../data/models/customer_order.dart';
import '../../data/models/customer_return.dart';
import '../../../account/data/repositories/customer_account_repository.dart';

class ReturnRequestPage extends StatefulWidget {
  final int orderId;
  const ReturnRequestPage({super.key, required this.orderId});
  @override
  State<ReturnRequestPage> createState() => _ReturnRequestPageState();
}

class _ReturnRequestPageState extends State<ReturnRequestPage> {
  late final CustomerAccountRepository _repository;
  late Future<CustomerOrder> _orderFuture;
  final _reason = TextEditingController();
  final Map<int, int> _quantities = {};
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _repository = CustomerAccountRepository(context.read<ApiClient>());
    _orderFuture = _repository.getOrder(widget.orderId);
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit(CustomerOrder order) async {
    final items = _quantities.entries.where((e) => e.value > 0)
      .map((e) => {'order_item_id': e.key, 'quantity': e.value}).toList();
    if (items.isEmpty || _reason.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('حداقل یک کالا و دلیل مرجوعی را وارد کنید.')));
      return;
    }
    setState(() => _submitting = true);
    try {
      final result = await _repository.requestReturn(order.id, reason: _reason.text.trim(), items: items);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('درخواست مرجوعی شماره ${result.id} ثبت شد.')));
      context.go('/returns/${result.id}');
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ثبت درخواست انجام نشد. ممکن است مهلت مرجوعی تمام شده یا شرایط سفارش مناسب نباشد.')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: const Text('درخواست مرجوعی')),
      body: FutureBuilder<CustomerOrder>(
        future: _orderFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError || !snapshot.hasData) return const Center(child: Text('اطلاعات سفارش دریافت نشد.'));
          final order = snapshot.data!;
          if (order.status != 'delivered') return const Center(child: Text('درخواست مرجوعی فقط برای سفارش تحویل‌شده قابل ثبت است.'));
          return ListView(padding: const EdgeInsets.all(16), children: [
            const Text('کالاهای موردنظر را انتخاب و تعداد مرجوعی را مشخص کنید. درخواست پس از بررسی فروشگاه تأیید یا رد می‌شود.'),
            const SizedBox(height: 12),
            ...order.items.map((item) {
              final current = _quantities[item.id] ?? 0;
              return Card(child: ListTile(
                title: Text(item.productName),
                subtitle: Text('${item.variantName} • تعداد خرید: ${PersianFormat.number(item.quantity)}'),
                trailing: SizedBox(width: 125, child: Row(children: [
                  IconButton(onPressed: current <= 0 ? null : () => setState(() => _quantities[item.id] = current - 1), icon: const Icon(Icons.remove_circle_outline)),
                  Text(PersianFormat.number(current)),
                  IconButton(onPressed: current >= item.quantity ? null : () => setState(() => _quantities[item.id] = current + 1), icon: const Icon(Icons.add_circle_outline)),
                ])),
              ));
            }),
            const SizedBox(height: 12),
            TextField(controller: _reason, maxLines: 3, decoration: const InputDecoration(labelText: 'دلیل کلی مرجوعی', hintText: 'علت درخواست را توضیح دهید', border: OutlineInputBorder())),
            const SizedBox(height: 16),
            FilledButton(onPressed: _submitting ? null : () => _submit(order), child: _submitting ? const CircularProgressIndicator() : const Text('ثبت درخواست مرجوعی')),
          ]);
        },
      ),
    ),
  );
}

class ReturnDetailsPage extends StatefulWidget {
  final int returnId;
  const ReturnDetailsPage({super.key, required this.returnId});
  @override
  State<ReturnDetailsPage> createState() => _ReturnDetailsPageState();
}

class _ReturnDetailsPageState extends State<ReturnDetailsPage> {
  late Future<CustomerReturn> _future;
  late final CustomerAccountRepository _repository;
  @override
  void initState() {
    super.initState();
    _repository = CustomerAccountRepository(context.read<ApiClient>());
    _future = _repository.getReturn(widget.returnId);
  }
  String _status(String value) => switch (value) {
    'requested' => 'در انتظار بررسی فروشگاه',
    'approved' => 'تأیید شده؛ در انتظار ارسال کالا',
    'rejected' => 'رد شده',
    'received' => 'کالا دریافت شده',
    _ => value,
  };
  String _refund(String value) => switch (value) {
    'not_started' => 'هنوز انجام نشده',
    'pending' => 'در انتظار بازپرداخت',
    'refunded' => 'بازپرداخت ثبت شده',
    _ => value,
  };
  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: const Text('پیگیری مرجوعی')),
      body: FutureBuilder<CustomerReturn>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError || !snapshot.hasData) return const Center(child: Text('اطلاعات درخواست دریافت نشد.'));
          final request = snapshot.data!;
          return ListView(padding: const EdgeInsets.all(16), children: [
            Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('درخواست مرجوعی ${PersianFormat.number(request.id)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 8),
              Text('وضعیت: ${_status(request.status)}'),
              Text('وضعیت بازپرداخت: ${_refund(request.refundStatus)}'),
              Text('مبلغ برآوردی بازپرداخت: ${PersianFormat.toman(request.refundAmount)}'),
              const Divider(),
              Text('دلیل: ${request.reason}'),
              if ((request.adminNote ?? '').isNotEmpty) Text('توضیح فروشگاه: ${request.adminNote}'),
              if ((request.refundReference ?? '').isNotEmpty) Text('شناسه رسید بازپرداخت: ${request.refundReference}'),
            ]))),
            const SizedBox(height: 12),
            ...request.items.map((item) => Card(child: ListTile(
              title: Text(item.productName ?? 'کالای سفارش'),
              subtitle: Text('${item.variantName ?? ''} • تعداد: ${PersianFormat.number(item.quantity)}'),
              trailing: Text(PersianFormat.toman(item.refundAmount)),
            ))),
          ]);
        },
      ),
    ),
  );
}
