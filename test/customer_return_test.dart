import 'package:flutter_test/flutter_test.dart';
import 'package:testapp/features/orders/data/models/customer_return.dart';

void main() {
  test('parses return request and item snapshot', () {
    final request = CustomerReturn.fromJson({
      'id': 9, 'order_id': 44, 'status': 'approved',
      'refund_status': 'not_started', 'refund_amount': 250000,
      'reason': 'کالا ایراد دارد', 'created_at': '2027-01-02T10:00:00Z',
      'items': [{
        'id': 3, 'order_item_id': 8, 'quantity': 1, 'refund_amount': 250000,
        'order_item': {'product_name': 'گوشی', 'variant_name': 'مشکی'},
      }],
    });
    expect(request.status, 'approved');
    expect(request.items.single.productName, 'گوشی');
    expect(request.items.single.refundAmount, 250000);
  });
}
