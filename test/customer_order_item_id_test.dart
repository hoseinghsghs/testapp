import 'package:flutter_test/flutter_test.dart';
import 'package:testapp/features/orders/data/models/customer_order.dart';
void main() {
  test('order items retain their server IDs for return requests', () {
    final order = CustomerOrder.fromJson({
      'id': 42, 'order_number': 'O-42', 'status': 'delivered',
      'payment_status': 'paid', 'total': 900,
      'items': [{'id': 81, 'product_name': 'کالا', 'variant_name': 'آبی', 'quantity': 2, 'unit_price': 450, 'line_total': 900}],
    });
    expect(order.items.single.id, 81);
  });
}
