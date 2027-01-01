import 'package:flutter_test/flutter_test.dart';
import 'package:testapp/core/network/idempotency_key_store.dart';

class MemoryKeyValueStorage implements KeyValueStorage {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }
}

void main() {
  group('IdempotencyKeyStore', () {
    late MemoryKeyValueStorage storage;
    late IdempotencyKeyStore keys;

    setUp(() {
      storage = MemoryKeyValueStorage();
      keys = IdempotencyKeyStore(storage: storage);
    });

    test('reuses checkout key for the same address and cart', () async {
      final items = [
        {'variant_id': 12, 'quantity': 2},
        {'variant_id': 13, 'quantity': 1},
      ];

      final first = await keys.checkoutKey(addressId: 5, items: items);
      final second = await keys.checkoutKey(addressId: 5, items: items);

      expect(second, first);
    });

    test('creates a new checkout key when address or cart changes', () async {
      final first = await keys.checkoutKey(
        addressId: 5,
        items: [{'variant_id': 12, 'quantity': 2}],
      );
      final changedAddress = await keys.checkoutKey(
        addressId: 6,
        items: [{'variant_id': 12, 'quantity': 2}],
      );
      final changedCart = await keys.checkoutKey(
        addressId: 6,
        items: [{'variant_id': 12, 'quantity': 3}],
      );

      expect(changedAddress, isNot(first));
      expect(changedCart, isNot(changedAddress));
    });

    test('reuses payment key per order and clears it after a final result', () async {
      final first = await keys.paymentKey(100);
      final retry = await keys.paymentKey(100);
      final anotherOrder = await keys.paymentKey(101);

      expect(retry, first);
      expect(anotherOrder, isNot(first));

      await keys.clearPaymentKey(100);
      expect(await keys.paymentKey(100), isNot(first));
    });

    test('checkout key can be cleared after order creation', () async {
      final first = await keys.checkoutKey(
        addressId: 5,
        items: [{'variant_id': 12, 'quantity': 1}],
      );
      await keys.clearCheckoutKey();
      final second = await keys.checkoutKey(
        addressId: 5,
        items: [{'variant_id': 12, 'quantity': 1}],
      );

      expect(second, isNot(first));
    });
  });
}
