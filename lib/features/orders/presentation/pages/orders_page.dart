import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/utils/persian_format.dart';
import '../../data/models/customer_order.dart';
import '../../../account/data/repositories/customer_account_repository.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  late final CustomerAccountRepository _repository;
  late Future<List<CustomerOrder>> _future;

  @override
  void initState() {
    super.initState();
    _repository = CustomerAccountRepository(context.read<ApiClient>());
    _future = _repository.getOrders();
  }

  Future<void> _refresh() async {
    final request = _repository.getOrders();
    setState(() => _future = request);
    await request;
  }

  String _status(String status) => switch (status) {
        'pending_payment' => 'در انتظار پرداخت',
        'paid' => 'پرداخت‌شده',
        'processing' => 'در حال آماده‌سازی',
        'shipped' => 'ارسال‌شده',
        'delivered' => 'تحویل‌شده',
        'cancelled' => 'لغوشده',
        'refunded' => 'مرجوع‌شده',
        'unpaid' => 'پرداخت‌نشده',
        'pending' => 'در انتظار تأیید',
        'failed' => 'ناموفق',
        _ => status,
      };

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('سفارش‌های من'),
            actions: [
              IconButton(
                tooltip: 'حساب کاربری',
                onPressed: () => context.push('/account'),
                icon: const Icon(Icons.person_outline),
              ),
              IconButton(
                tooltip: 'نشانی‌های من',
                onPressed: () => context.push('/addresses'),
                icon: const Icon(Icons.location_on_outlined),
              ),
              IconButton(
                tooltip: 'پیگیری مرجوعی‌ها',
                onPressed: () => context.push('/returns'),
                icon: const Icon(Icons.assignment_return_outlined),
              ),
              IconButton(
                tooltip: 'خروج',
                onPressed: () => context.read<AuthCubit>().logout(),
                icon: const Icon(Icons.logout),
              ),
            ],
          ),
          body: FutureBuilder<List<CustomerOrder>>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('دریافت سفارش‌ها ناموفق بود.'),
                      TextButton(
                        onPressed: _refresh,
                        child: const Text('تلاش دوباره'),
                      ),
                    ],
                  ),
                );
              }
              final orders = snapshot.data ?? [];
              if (orders.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.receipt_long_outlined, size: 48),
                      const SizedBox(height: 12),
                      const Text('هنوز سفارشی ثبت نکرده‌اید.'),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () => context.go('/'),
                        child: const Text('مشاهده محصولات'),
                      ),
                    ],
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: _refresh,
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: orders.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        title: Text(
                          'سفارش ${PersianFormat.number(order.id)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            '${_status(order.status)} • ${_status(order.paymentStatus)}\n'
                            'تاریخ ثبت: ${PersianFormat.date(order.createdAt)}',
                          ),
                        ),
                        isThreeLine: true,
                        trailing: Text(
                          PersianFormat.toman(order.total),
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                        ),
                        onTap: () => context.push('/orders/${order.id}'),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      );
}
