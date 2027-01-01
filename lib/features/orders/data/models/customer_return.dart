class CustomerReturnItem {
  final int id, orderItemId, quantity, refundAmount;
  final String? reason, productName, variantName;
  const CustomerReturnItem({required this.id, required this.orderItemId, required this.quantity, required this.refundAmount, this.reason, this.productName, this.variantName});
  factory CustomerReturnItem.fromJson(Map<String, dynamic> json) {
    final orderItem = json['order_item'] is Map ? Map<String, dynamic>.from(json['order_item'] as Map) : <String, dynamic>{};
    return CustomerReturnItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      orderItemId: (json['order_item_id'] as num?)?.toInt() ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      refundAmount: (json['refund_amount'] as num?)?.toInt() ?? 0,
      reason: json['reason']?.toString(),
      productName: orderItem['product_name']?.toString(),
      variantName: orderItem['variant_name']?.toString(),
    );
  }
}

class CustomerReturn {
  final int id, orderId, refundAmount;
  final String status, refundStatus, reason;
  final String? adminNote, refundReference;
  final DateTime? createdAt, reviewedAt, receivedAt, refundedAt;
  final List<CustomerReturnItem> items;
  const CustomerReturn({required this.id, required this.orderId, required this.refundAmount, required this.status, required this.refundStatus, required this.reason, required this.items, this.adminNote, this.refundReference, this.createdAt, this.reviewedAt, this.receivedAt, this.refundedAt});
  factory CustomerReturn.fromJson(Map<String, dynamic> json) => CustomerReturn(
    id: (json['id'] as num).toInt(),
    orderId: (json['order_id'] as num).toInt(),
    refundAmount: (json['refund_amount'] as num?)?.toInt() ?? 0,
    status: json['status']?.toString() ?? '',
    refundStatus: json['refund_status']?.toString() ?? '',
    reason: json['reason']?.toString() ?? '',
    adminNote: json['admin_note']?.toString(),
    refundReference: json['refund_reference']?.toString(),
    createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
    reviewedAt: DateTime.tryParse(json['reviewed_at']?.toString() ?? ''),
    receivedAt: DateTime.tryParse(json['received_at']?.toString() ?? ''),
    refundedAt: DateTime.tryParse(json['refunded_at']?.toString() ?? ''),
    items: (json['items'] as List? ?? const []).map((e) => CustomerReturnItem.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
  );
}
