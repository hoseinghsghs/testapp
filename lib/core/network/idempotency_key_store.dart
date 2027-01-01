import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class KeyValueStorage {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class SecureKeyValueStorage implements KeyValueStorage {
  final FlutterSecureStorage storage;

  const SecureKeyValueStorage({
    this.storage = const FlutterSecureStorage(),
  });

  @override
  Future<String?> read(String key) => storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => storage.delete(key: key);
}

class IdempotencyKeyStore {
  static const _checkoutStorageKey = 'checkout_idempotency_state';
  final KeyValueStorage _storage;

  IdempotencyKeyStore({KeyValueStorage? storage})
      : _storage = storage ?? const SecureKeyValueStorage();

  Future<String> checkoutKey({
    required int addressId,
    required List<Map<String, int>> items,
  }) async {
    final fingerprint = jsonEncode({
      'address_id': addressId,
      'items': items,
    });

    final saved = await _storage.read(_checkoutStorageKey);
    if (saved != null && saved.isNotEmpty) {
      try {
        final data = jsonDecode(saved);
        if (data is Map &&
            data['fingerprint'] == fingerprint &&
            data['key'] is String &&
            (data['key'] as String).isNotEmpty) {
          return data['key'] as String;
        }
      } catch (_) {
        // داده خراب است؛ کلید تازه ساخته می‌شود.
      }
    }

    final key = 'flutter-checkout-${DateTime.now().microsecondsSinceEpoch}';
    await _storage.write(
      _checkoutStorageKey,
      jsonEncode({'fingerprint': fingerprint, 'key': key}),
    );
    return key;
  }

  Future<void> clearCheckoutKey() => _storage.delete(_checkoutStorageKey);

  Future<String> paymentKey(int orderId) async {
    final storageKey = 'payment_idempotency_$orderId';
    final saved = await _storage.read(storageKey);
    if (saved != null && saved.isNotEmpty) return saved;

    final key =
        'flutter-payment-$orderId-${DateTime.now().microsecondsSinceEpoch}';
    await _storage.write(storageKey, key);
    return key;
  }

  Future<void> clearPaymentKey(int orderId) =>
      _storage.delete('payment_idempotency_$orderId');
}
