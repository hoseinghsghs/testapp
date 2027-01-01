import 'package:dio/dio.dart';

import '../../../../core/network/idempotency_key_store.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/utils/api_response_parser.dart';
import '../../../orders/data/models/customer_order.dart';
import '../../../orders/data/models/customer_return.dart';
import '../models/customer_address.dart';

class CustomerAccountRepository {
  final ApiClient _api;
  final IdempotencyKeyStore _idempotencyKeys;

  CustomerAccountRepository(
    this._api, {
    IdempotencyKeyStore? idempotencyKeys,
  }) : _idempotencyKeys = idempotencyKeys ?? IdempotencyKeyStore();

  Future<String> checkoutIdempotencyKey({
    required int addressId,
    required List<Map<String, int>> items,
  }) {
    return _idempotencyKeys.checkoutKey(addressId: addressId, items: items);
  }

  Future<void> clearCheckoutIdempotencyKey() =>
      _idempotencyKeys.clearCheckoutKey();

  Future<String> paymentIdempotencyKey(int orderId) =>
      _idempotencyKeys.paymentKey(orderId);

  Future<void> clearPaymentIdempotencyKey(int orderId) =>
      _idempotencyKeys.clearPaymentKey(orderId);

  Future<List<CustomerAddress>> getAddresses() async {
    final response = await _api.get('/addresses');
    return extractApiRows(response.data)
        .map(CustomerAddress.fromJson)
        .toList(growable: false);
  }

  Future<CustomerAddress> createAddress({
    String? title,
    required String recipientName,
    required String phone,
    required String province,
    required String city,
    required String addressLine,
    String? postalCode,
  }) async {
    final response = await _api.post('/addresses', data: {
      'title': title,
      'recipient_name': recipientName,
      'phone': phone,
      'province': province,
      'city': city,
      'address_line': addressLine,
      'postal_code': postalCode,
    });
    return CustomerAddress.fromJson(
      Map<String, dynamic>.from(response.data['data'] as Map),
    );
  }

  Future<CustomerAddress> updateAddress(
    int addressId, {
    String? title,
    required String recipientName,
    required String phone,
    required String province,
    required String city,
    required String addressLine,
    String? postalCode,
  }) async {
    final response = await _api.put('/addresses/$addressId', data: {
      'title': title,
      'recipient_name': recipientName,
      'phone': phone,
      'province': province,
      'city': city,
      'address_line': addressLine,
      'postal_code': postalCode,
    });
    return CustomerAddress.fromJson(
      Map<String, dynamic>.from(response.data['data'] as Map),
    );
  }

  Future<void> deleteAddress(int addressId) async {
    await _api.delete('/addresses/$addressId');
  }

  Future<void> setDefaultAddress(int addressId) async {
    await _api.patch('/addresses/$addressId/default');
  }

  Future<CustomerOrder> checkout({
    required int addressId,
    required List<Map<String, int>> items,
    required String idempotencyKey,
  }) async {
    final response = await _api.post(
      '/checkout',
      data: {'address_id': addressId, 'items': items},
      options: Options(headers: {'Idempotency-Key': idempotencyKey}),
    );
    return CustomerOrder.fromJson(
      Map<String, dynamic>.from(response.data['data'] as Map),
    );
  }

  Future<List<CustomerOrder>> getOrders() async {
    final response = await _api.get('/orders');
    return extractApiRows(response.data)
        .map(CustomerOrder.fromJson)
        .toList(growable: false);
  }

  Future<CustomerOrder> getOrder(int orderId) async {
    final response = await _api.get('/orders/$orderId');
    return CustomerOrder.fromJson(
      Map<String, dynamic>.from(response.data['data'] as Map),
    );
  }

  Future<void> cancelOrder(int orderId) async {
    await _api.post('/orders/$orderId/cancel');
  }

  Future<String> initiatePayment(int orderId, String idempotencyKey) async {
    final response = await _api.post(
      '/orders/$orderId/payment',
      options: Options(
        headers: {'Idempotency-Key': idempotencyKey},
        responseType: ResponseType.plain,
      ),
    );
    if (response.data is! String || (response.data as String).isEmpty) {
      throw const FormatException('پاسخ درگاه پرداخت معتبر نیست.');
    }
    return response.data as String;
  }

  Future<List<CustomerReturn>> getReturns() async {
    final response = await _api.get('/returns');
    return extractApiRows(response.data)
        .map(CustomerReturn.fromJson)
        .toList(growable: false);
  }

  Future<CustomerReturn> requestReturn(
    int orderId, {
    required String reason,
    required List<Map<String, int>> items,
  }) async {
    final response = await _api.post(
      '/orders/$orderId/returns',
      data: {'reason': reason, 'items': items},
    );
    return CustomerReturn.fromJson(
      Map<String, dynamic>.from(response.data['data'] as Map),
    );
  }

  Future<CustomerReturn> getReturn(int returnId) async {
    final response = await _api.get('/returns/$returnId');
    return CustomerReturn.fromJson(
      Map<String, dynamic>.from(response.data['data'] as Map),
    );
  }

  Future<Map<String, dynamic>> getPaymentStatus(int orderId) async {
    final response = await _api.get('/orders/$orderId/payment-status');
    return Map<String, dynamic>.from(response.data['data'] as Map);
  }
}
