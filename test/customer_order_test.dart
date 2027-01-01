import 'package:flutter_test/flutter_test.dart';
import 'package:testapp/features/orders/data/models/customer_order.dart';

void main() {
  test('parses order snapshot, tracking and item details', () {
    final order = CustomerOrder.fromJson({
      'id': 42,
      'order_number': 'ORD-42',
      'status': 'shipped',
      'payment_status': 'paid',
      'subtotal': 1200000,
      'discount_total': 100000,
      'shipping_fee': 50000,
      'total': 1150000,
      'recipient_name': 'مشتری',
      'phone': '09120000000',
      'province': 'اصفهان',
      'city': 'اصفهان',
      'address_line': 'خیابان نمونه',
      'postal_code': '1234567890',
      'shipping_method': 'پست',
      'tracking_code': 'TRK123',
      'created_at': '2027-01-02T10:00:00Z',
      'items': [{
        'product_name': 'گوشی',
        'variant_name': 'مشکی',
        'unit_price': 1200000,
        'quantity': 1,
        'line_total': 1200000,
      }],
    });

    expect(order.orderNumber, 'ORD-42');
    expect(order.trackingCode, 'TRK123');
    expect(order.city, 'اصفهان');
    expect(order.items.single.variantName, 'مشکی');
    expect(order.canCancel, isFalse);
  });

  test('only unpaid pending orders can be cancelled', () {
    final order = CustomerOrder.fromJson({
      'id': 3, 'order_number': 'ORD-3', 'status': 'pending_payment',
      'payment_status': 'unpaid', 'total': 500,
    });
    expect(order.canCancel, isTrue);
  });
}
