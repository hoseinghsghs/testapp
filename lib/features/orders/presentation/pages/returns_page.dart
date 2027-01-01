import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/utils/persian_format.dart';
import '../../../account/data/repositories/customer_account_repository.dart';
import '../../data/models/customer_return.dart';

class ReturnsPage extends StatefulWidget {
  const ReturnsPage({super.key});

  @override
  State<ReturnsPage> createState() => _ReturnsPageState();
}

class _ReturnsPageState extends State<ReturnsPage> {
  late final CustomerAccountRepository _repository;
  late Future<List<CustomerReturn>> _future;

  @override
  void initState() {
    super.initState();
    _repository = CustomerAccountRepository(context.read<ApiClient>());
    _future = _repository.getReturns();
  }

  Future<void> _refresh() async {
    final request = _repository.getReturns();
    setState(() => _future = request);
    await request;
  }

  String _status(String value) => switch (value) {
        'requested' => 'در انتظار بررسی',
        'approved' => 'تأیید شده',
        'rejected' => 'رد شده',
        'received' => 'کالا دریافت شده',
        _ => value,
      };

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(title: const Text('درخواست‌های مرجوعی')),
          body: FutureBuilder<List<CustomerReturn>>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: TextButton(
                    onPressed: _refresh,
                    child: const Text('دریافت اطلاعات ناموفق بود؛ تلاش دوباره'),
                  ),
                );
              }
              final returns = snapshot.data ?? [];
              if (returns.isEmpty) {
                return const Center(
                  child: Text('هنوز درخواست مرجوعی ثبت نکرده‌اید.'),
                );
              }
              return RefreshIndicator(
                onRefresh: _refresh,
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: returns.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final request = returns[index];
                    return Card(
                      child: ListTile(
                        title: Text(
                          'درخواست مرجوعی ${PersianFormat.number(request.id)}',
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            '${_status(request.status)}\n'
                            'تاریخ ثبت: ${PersianFormat.date(request.createdAt)}',
                          ),
                        ),
                        isThreeLine: true,
                        trailing: Text(
                          PersianFormat.toman(request.refundAmount),
                        ),
                        onTap: () => context.push('/returns/${request.id}'),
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
