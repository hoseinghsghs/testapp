import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/network/api_client.dart';
import '../../data/models/customer_order.dart';
import '../../../account/data/repositories/customer_account_repository.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});
  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  late Future<List<CustomerOrder>> _future;
  @override
  void initState() {
    super.initState();
    _future = CustomerAccountRepository(context.read<ApiClient>()).getOrders();
  }

  String _status(String status) => switch (status) {
    'pending_payment' => 'در انتظار پرداخت', 'paid' => 'پرداخت‌شده',
    'processing' => 'در حال آماده‌سازی', 'shipped' => 'ارسال‌شده',
    'delivered' => 'تحویل‌شده', 'cancelled' => 'لغوشده',
    'refunded' => 'مرجوع‌شده', 'unpaid' => 'پرداخت‌نشده',
    'pending' => 'در انتظار تأیید', 'failed' => 'ناموفق',
    _ => status,
  };

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: const Text('سفارش‌های من'), actions: [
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
        IconButton(tooltip: 'خروج', onPressed: () => context.read<AuthCubit>().logout(), icon: const Icon(Icons.logout)),
      ]),
      body: FutureBuilder<List<CustomerOrder>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError) return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('دریافت سفارش‌ها ناموفق بود.'),
            TextButton(onPressed: () => setState(() => _future = CustomerAccountRepository(context.read<ApiClient>()).getOrders()), child: const Text('تلاش دوباره')),
          ]));
          final orders = snapshot.data ?? [];
          if (orders.isEmpty) return const Center(child: Text('هنوز سفارشی ثبت نکرده‌اید.'));
          return RefreshIndicator(
            onRefresh: () async => setState(() => _future = CustomerAccountRepository(context.read<ApiClient>()).getOrders()),
            child: ListView.builder(
              padding: const EdgeInsets.all(16), itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                return Card(child: ListTile(
                  title: Text('سفارش ${order.orderNumber}'),
                  subtitle: Text('${_status(order.status)} • ${_status(order.paymentStatus)}'),
                  trailing: Text('${order.total} تومان'),
                  onTap: () => context.push('/orders/${order.id}'),
                ));
              },
            ),
          );
        },
      ),
    ),
  );
}
