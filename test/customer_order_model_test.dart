import 'package:flutter_test/flutter_test.dart';
import 'package:testapp/features/orders/data/models/customer_order.dart';

void main() {
  test('customer order reads recipient phone and shipping amounts from API', () {
    final order = CustomerOrder.fromJson({
      'id': 42,
      'order_number': 'ORD-42',
      'status': 'pending_payment',
      'payment_status': 'unpaid',
      'subtotal': 1200000,
      'discount_total': 100000,
      'shipping_fee': 35000,
      'total': 1135000,
      'recipient_name': 'مشتری',
      'recipient_phone': '09120000000',
      'province': 'اصفهان',
      'city': 'اصفهان',
      'address_line': 'خیابان نمونه',
      'items': [],
    });

    expect(order.phone, '09120000000');
    expect(order.subtotal, 1200000);
    expect(order.discountTotal, 100000);
    expect(order.shippingFee, 35000);
    expect(order.total, 1135000);
  });
}
