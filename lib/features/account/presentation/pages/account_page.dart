import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/presentation/cubit/auth_cubit.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select<AuthCubit, Map<String, dynamic>?>(
      (cubit) => cubit.state.user,
    );
    final colors = Theme.of(context).colorScheme;
    final name = user?['name']?.toString().trim();
    final phone = user?['phone']?.toString().trim();
    final email = user?['email']?.toString().trim();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('حساب کاربری')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: colors.primaryContainer,
                      child: Icon(
                        Icons.person_outline,
                        size: 32,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name == null || name.isEmpty ? 'کاربر فروشگاه' : name,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 5),
                          Text(phone?.isNotEmpty == true ? phone! : 'شماره موبایل ثبت نشده'),
                          if (email?.isNotEmpty == true) ...[
                            const SizedBox(height: 3),
                            Text(email!),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'مدیریت حساب',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            _AccountTile(
              icon: Icons.location_on_outlined,
              title: 'نشانی‌های من',
              subtitle: 'افزودن و مدیریت نشانی‌های تحویل',
              onTap: () => context.push('/addresses'),
            ),
            _AccountTile(
              icon: Icons.receipt_long_outlined,
              title: 'سفارش‌های من',
              subtitle: 'مشاهده وضعیت و جزئیات سفارش‌ها',
              onTap: () => context.push('/orders'),
            ),
            _AccountTile(
              icon: Icons.assignment_return_outlined,
              title: 'درخواست‌های مرجوعی',
              subtitle: 'پیگیری درخواست‌های ثبت‌شده',
              onTap: () => context.push('/returns'),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: () => context.read<AuthCubit>().logout(),
              icon: const Icon(Icons.logout),
              label: const Text('خروج از حساب کاربری'),
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.error,
                side: BorderSide(color: colors.error.withValues(alpha: 0.5)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _AccountTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_left),
        onTap: onTap,
      ),
    );
  }
}
