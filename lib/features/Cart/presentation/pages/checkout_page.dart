import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/utils/persian_format.dart';
import '../../../account/data/models/customer_address.dart';
import '../../../account/data/repositories/customer_account_repository.dart';
import '../cubit/cart_cubit.dart';
import '../cubit/cart_state.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});
  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  late final CustomerAccountRepository _repository;
  late Future<List<CustomerAddress>> _addressesFuture;
  int? _selectedAddressId;
  bool _submitting = false;
  String? _error;

  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _province = TextEditingController();
  final _city = TextEditingController();
  final _address = TextEditingController();
  final _postal = TextEditingController();

  @override
  void initState() {
    super.initState();
    _repository = CustomerAccountRepository(context.read<ApiClient>());
    _addressesFuture = _repository.getAddresses();
  }

  @override
  void dispose() {
    _name.dispose(); _phone.dispose(); _province.dispose();
    _city.dispose(); _address.dispose(); _postal.dispose();
    super.dispose();
  }

  Future<void> _addAddress() async {
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('افزودن نشانی'),
          content: SizedBox(
            width: 420,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  _field(_name, 'نام تحویل‌گیرنده'),
                  _field(_phone, 'شماره موبایل', keyboard: TextInputType.phone),
                  _field(_province, 'استان'),
                  _field(_city, 'شهر'),
                  _field(_address, 'نشانی کامل', maxLines: 3),
                  _field(_postal, 'کد پستی (اختیاری)', required: false),
                ]),
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('انصراف')),
            FilledButton(
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;
                try {
                  await _repository.createAddress(
                    recipientName: _name.text.trim(),
                    phone: _phone.text.trim(),
                    province: _province.text.trim(),
                    city: _city.text.trim(),
                    addressLine: _address.text.trim(),
                    postalCode: _postal.text.trim().isEmpty ? null : _postal.text.trim(),
                  );
                  if (dialogContext.mounted) Navigator.pop(dialogContext, true);
                } catch (e) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(SnackBar(content: Text(_errorText(e))));
                }
              },
              child: const Text('ذخیره نشانی'),
            ),
          ],
        ),
      ),
    );
    if (saved == true && mounted) {
      setState(() {
        _selectedAddressId = null;
        _addressesFuture = _repository.getAddresses();
      });
    }
  }

  Widget _field(TextEditingController controller, String label,
      {TextInputType keyboard = TextInputType.text, int maxLines = 1, bool required = true}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        maxLines: maxLines,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        validator: (value) => required && (value == null || value.trim().isEmpty)
            ? 'این فیلد الزامی است' : null,
      ),
    );
  }

  String _errorText(Object error) {
    if (error.toString().contains('DioException')) return 'ارتباط با سرور برقرار نشد یا اطلاعات نشانی معتبر نیست.';
    return error.toString();
  }

  Future<void> _submit() async {
    if (_selectedAddressId == null) {
      setState(() => _error = 'لطفاً یک نشانی تحویل انتخاب کنید.');
      return;
    }
    final cart = context.read<CartCubit>().state;
    if (cart.isEmpty) return;
    setState(() { _submitting = true; _error = null; });
    try {
      final items = cart.items.map((item) => {
        'variant_id': item.variant.id,
        'quantity': item.quantity,
      }).toList();
      final idempotencyKey = await _repository.checkoutIdempotencyKey(
        addressId: _selectedAddressId!,
        items: items,
      );
      final order = await _repository.checkout(
        addressId: _selectedAddressId!,
        items: items,
        idempotencyKey: idempotencyKey,
      );
      if (!mounted) return;
      context.read<CartCubit>().clearCart();
      await _repository.clearCheckoutIdempotencyKey();
      context.go('/payment/${order.id}');
    } catch (error) {
      if (mounted) setState(() => _error = _errorText(error));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('تکمیل سفارش')),
        body: FutureBuilder<List<CustomerAddress>>(
          future: _addressesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text(_errorText(snapshot.error!)));
            }
            final addresses = snapshot.data ?? [];
            if (_selectedAddressId == null && addresses.isNotEmpty) {
              _selectedAddressId = addresses.firstWhere(
                (a) => a.isDefault, orElse: () => addresses.first,
              ).id;
            }
            return BlocBuilder<CartCubit, CartState>(
              builder: (context, cart) => ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Text('نشانی تحویل', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  if (addresses.isEmpty)
                    const Text('هنوز نشانی‌ای ثبت نکرده‌اید.')
                  else
                    ...addresses.map((address) => Card(
                      child: RadioListTile<int>(
                        value: address.id,
                        groupValue: _selectedAddressId,
                        onChanged: (value) => setState(() => _selectedAddressId = value),
                        title: Text('${address.city}، ${address.province}'),
                        subtitle: Text('${address.recipientName} • ${address.phone}\n${address.addressLine}'),
                        isThreeLine: true,
                      ),
                    )),
                  OutlinedButton.icon(
                    onPressed: _addAddress,
                    icon: const Icon(Icons.add_location_alt_outlined),
                    label: const Text('افزودن نشانی جدید'),
                  ),
                  const Divider(height: 32),
                  const Text('خلاصه سفارش', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ...cart.items.map((item) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(item.product.name),
                    subtitle: Text('${item.variant.name} × ${PersianFormat.number(item.quantity)}'),
                    trailing: Text(PersianFormat.toman(item.totalPrice)),
                  )),
                  ListTile(
                    title: const Text('جمع اقلام (هزینه ارسال در سرور محاسبه می‌شود)'),
                    trailing: Text(PersianFormat.toman(cart.totalPrice), style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  if (_error != null) Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(_error!, style: const TextStyle(color: Colors.red)),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _submitting || cart.isEmpty || addresses.isEmpty ? null : _submit,
                    child: _submitting
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('ثبت سفارش و ادامه پرداخت'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
