import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/utils/persian_format.dart';
import '../../../account/data/repositories/customer_account_repository.dart';
import '../../data/models/customer_order.dart';

class OrderDetailsPage extends StatefulWidget {
  final int orderId;

  const OrderDetailsPage({super.key, required this.orderId});

  @override
  State<OrderDetailsPage> createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends State<OrderDetailsPage> {
  late final CustomerAccountRepository _repository;
  late Future<CustomerOrder> _future;
  bool _cancelling = false;

  @override
  void initState() {
    super.initState();
    _repository = CustomerAccountRepository(context.read<ApiClient>());
    _future = _repository.getOrder(widget.orderId);
  }

  String _orderStatus(String value) => switch (value) {
        'pending_payment' => 'در انتظار پرداخت',
        'paid' => 'پرداخت‌شده',
        'processing' => 'در حال آماده‌سازی',
        'shipped' => 'ارسال‌شده',
        'delivered' => 'تحویل‌شده',
        'cancelled' => 'لغوشده',
        'refunded' => 'مرجوع‌شده',
        _ => value,
      };

  String _paymentStatus(String value) => switch (value) {
        'unpaid' => 'پرداخت‌نشده',
        'pending' => 'در انتظار تأیید',
        'paid' => 'پرداخت‌شده',
        'failed' => 'ناموفق',
        'refunded' => 'مستردشده',
        _ => value,
      };

  Future<void> _cancel() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('لغو سفارش'),
        content: const Text(
          'آیا از لغو این سفارش مطمئن هستید؟ موجودی رزروشده آزاد می‌شود.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('بازگشت'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('لغو سفارش'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _cancelling = true);
    try {
      await _repository.cancelOrder(widget.orderId);
      if (!mounted) return;
      setState(() => _future = _repository.getOrder(widget.orderId));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('سفارش لغو شد.')),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('لغو سفارش ممکن نشد؛ وضعیت سفارش را بررسی کنید.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _cancelling = false);
    }
  }

  Widget _row(String title, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 112,
              child: Text(
                title,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Expanded(child: Text(value.isEmpty ? 'ثبت نشده' : value)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(title: const Text('جزئیات سفارش')),
          body: FutureBuilder<CustomerOrder>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError || !snapshot.hasData) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('دریافت جزئیات سفارش ممکن نشد.'),
                      TextButton(
                        onPressed: () => setState(
                          () => _future = _repository.getOrder(widget.orderId),
                        ),
                        child: const Text('تلاش دوباره'),
                      ),
                    ],
                  ),
                );
              }
              final order = snapshot.data!;
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'سفارش ${order.orderNumber}',
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _row('وضعیت سفارش', _orderStatus(order.status)),
                          _row('وضعیت پرداخت', _paymentStatus(order.paymentStatus)),
                          if (order.createdAt != null)
                            _row(
                              'تاریخ ثبت',
                              '${order.createdAt!.year}/${order.createdAt!.month.toString().padLeft(2, '0')}/${order.createdAt!.day.toString().padLeft(2, '0')}',
                            ),
                          _row('روش ارسال', order.shippingMethod ?? ''),
                          _row('کد رهگیری', order.trackingCode ?? ''),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'نشانی تحویل',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _row('تحویل‌گیرنده', order.recipientName),
                          _row('موبایل', order.phone),
                          _row('استان و شهر', '${order.province}، ${order.city}'),
                          _row('نشانی', order.addressLine),
                          _row('کد پستی', order.postalCode ?? ''),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'اقلام سفارش',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          ...order.items.map(
                            (item) => ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(item.productName),
                              subtitle: Text(
                                '${item.variantName} × ${PersianFormat.number(item.quantity)}',
                              ),
                              trailing: Text(PersianFormat.toman(item.lineTotal)),
                            ),
                          ),
                          const Divider(),
                          _row('جمع کالاها', PersianFormat.toman(order.subtotal)),
                          _row('تخفیف', PersianFormat.toman(order.discountTotal)),
                          _row('هزینه ارسال', PersianFormat.toman(order.shippingFee)),
                          _row('مبلغ نهایی', PersianFormat.toman(order.total)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (order.paymentStatus != 'paid' && order.status != 'cancelled')
                    FilledButton.icon(
                      onPressed: () => context.push('/payment/${order.id}'),
                      icon: const Icon(Icons.payment),
                      label: const Text('ادامه پرداخت'),
                    ),
                  if (order.status == 'delivered')
                    OutlinedButton.icon(
                      onPressed: () => context.push('/orders/${order.id}/return'),
                      icon: const Icon(Icons.assignment_return),
                      label: const Text('درخواست مرجوعی کالا'),
                    ),
                  if (order.canCancel)
                    OutlinedButton(
                      onPressed: _cancelling ? null : _cancel,
                      child: _cancelling
                          ? const CircularProgressIndicator()
                          : const Text('لغو سفارش'),
                    ),
                ],
              );
            },
          ),
        ),
      );
}
