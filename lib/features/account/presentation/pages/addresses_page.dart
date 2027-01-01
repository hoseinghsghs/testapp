import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_client.dart';
import '../../data/models/customer_address.dart';
import '../../data/repositories/customer_account_repository.dart';

class AddressesPage extends StatefulWidget {
  const AddressesPage({super.key});

  @override
  State<AddressesPage> createState() => _AddressesPageState();
}

class _AddressesPageState extends State<AddressesPage> {
  late final CustomerAccountRepository _repository;
  late Future<List<CustomerAddress>> _future;

  @override
  void initState() {
    super.initState();
    _repository = CustomerAccountRepository(context.read<ApiClient>());
    _future = _repository.getAddresses();
  }

  void _reload() {
    setState(() => _future = _repository.getAddresses());
  }

  Future<void> _editAddress([CustomerAddress? address]) async {
    final formKey = GlobalKey<FormState>();
    final title = TextEditingController(text: address?.title ?? '');
    final recipient = TextEditingController(text: address?.recipientName ?? '');
    final phone = TextEditingController(text: address?.phone ?? '');
    final province = TextEditingController(text: address?.province ?? '');
    final city = TextEditingController(text: address?.city ?? '');
    final line = TextEditingController(text: address?.addressLine ?? '');
    final postal = TextEditingController(text: address?.postalCode ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text(address == null ? 'افزودن نشانی' : 'ویرایش نشانی'),
          content: SizedBox(
            width: 440,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _field(title, 'عنوان نشانی (مثلاً خانه یا محل کار)', required: false),
                  _field(recipient, 'نام تحویل‌گیرنده'),
                    _field(phone, 'شماره موبایل', keyboard: TextInputType.phone),
                    _field(province, 'استان'),
                    _field(city, 'شهر'),
                    _field(line, 'نشانی کامل', maxLines: 3),
                    _field(postal, 'کد پستی (اختیاری)', required: false),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('انصراف'),
            ),
            FilledButton(
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;
                try {
                  if (address == null) {
                    await _repository.createAddress(
                      title: title.text.trim().isEmpty ? null : title.text.trim(),
                      recipientName: recipient.text.trim(),
                      phone: phone.text.trim(),
                      province: province.text.trim(),
                      city: city.text.trim(),
                      addressLine: line.text.trim(),
                      postalCode: postal.text.trim().isEmpty ? null : postal.text.trim(),
                    );
                  } else {
                    await _repository.updateAddress(
                      address.id,
                      title: title.text.trim().isEmpty ? null : title.text.trim(),
                      recipientName: recipient.text.trim(),
                      phone: phone.text.trim(),
                      province: province.text.trim(),
                      city: city.text.trim(),
                      addressLine: line.text.trim(),
                      postalCode: postal.text.trim().isEmpty ? null : postal.text.trim(),
                    );
                  }
                  if (dialogContext.mounted) Navigator.pop(dialogContext, true);
                } catch (_) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('ذخیره نشانی انجام نشد. اطلاعات را بررسی کنید.')),
                    );
                  }
                }
              },
              child: const Text('ذخیره'),
            ),
          ],
        ),
      ),
    );

    title.dispose();
    recipient.dispose();
    phone.dispose();
    province.dispose();
    city.dispose();
    line.dispose();
    postal.dispose();

    if (saved == true && mounted) _reload();
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType keyboard = TextInputType.text,
    int maxLines = 1,
    bool required = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        maxLines: maxLines,
        decoration: InputDecoration(labelText: label),
        validator: (value) => required && (value == null || value.trim().isEmpty)
            ? 'این فیلد الزامی است'
            : null,
      ),
    );
  }

  Future<void> _makeDefault(CustomerAddress address) async {
    try {
      await _repository.setDefaultAddress(address.id);
      if (mounted) {
        _reload();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('نشانی پیش‌فرض تغییر کرد.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تغییر نشانی پیش‌فرض انجام نشد.')),
        );
      }
    }
  }

  Future<void> _delete(CustomerAddress address) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف نشانی'),
        content: const Text('از حذف این نشانی مطمئن هستید؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('بازگشت'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _repository.deleteAddress(address.id);
      if (mounted) _reload();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('حذف نشانی انجام نشد.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(title: const Text('نشانی‌های من')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _editAddress(),
            icon: const Icon(Icons.add),
            label: const Text('افزودن نشانی'),
          ),
          body: FutureBuilder<List<CustomerAddress>>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: TextButton(
                    onPressed: _reload,
                    child: const Text('دریافت نشانی‌ها ناموفق بود؛ تلاش دوباره'),
                  ),
                );
              }
              final addresses = snapshot.data ?? [];
              if (addresses.isEmpty) {
                return const Center(child: Text('هنوز نشانی‌ای ثبت نکرده‌اید.'));
              }
              return RefreshIndicator(
                onRefresh: () async {
                  _reload();
                  await _future;
                },
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  itemCount: addresses.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final address = addresses[index];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    (address.title?.isNotEmpty ?? false)
                                        ? address.title!
                                        : '${address.city}، ${address.province}',
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                ),
                                if (address.isDefault)
                                  const Chip(
                                    avatar: Icon(Icons.check_circle, size: 17),
                                    label: Text('پیش‌فرض'),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text('${address.recipientName} • ${address.phone}'),
                            const SizedBox(height: 4),
                            Text(address.addressLine),
                            if ((address.postalCode ?? '').isNotEmpty)
                              Text('کد پستی: ${address.postalCode}'),
                            const Divider(height: 24),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                TextButton.icon(
                                  onPressed: () => _editAddress(address),
                                  icon: const Icon(Icons.edit_outlined),
                                  label: const Text('ویرایش'),
                                ),
                                TextButton.icon(
                                  onPressed: () => _delete(address),
                                  icon: const Icon(Icons.delete_outline),
                                  label: const Text('حذف'),
                                ),
                                if (!address.isDefault)
                                  TextButton.icon(
                                    onPressed: () => _makeDefault(address),
                                    icon: const Icon(Icons.star_outline),
                                    label: const Text('انتخاب پیش‌فرض'),
                                  ),
                              ],
                            ),
                          ],
                        ),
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
