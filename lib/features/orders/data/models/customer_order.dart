class CustomerOrderItem {
  final String productName, variantName;
  final int id, unitPrice, quantity, lineTotal;
  const CustomerOrderItem({required this.id, required this.productName, required this.variantName, required this.unitPrice, required this.quantity, required this.lineTotal});
  factory CustomerOrderItem.fromJson(Map<String, dynamic> json) => CustomerOrderItem(
    id: (json['id'] as num?)?.toInt() ?? 0,
    productName: json['product_name']?.toString() ?? '',
    variantName: json['variant_name']?.toString() ?? '',
    unitPrice: (json['unit_price'] as num?)?.toInt() ?? 0,
    quantity: (json['quantity'] as num?)?.toInt() ?? 0,
    lineTotal: (json['line_total'] as num?)?.toInt() ?? 0,
  );
}

class CustomerOrder {
  final int id, total, subtotal, discountTotal, shippingFee;
  final String orderNumber, status, paymentStatus;
  final List<CustomerOrderItem> items;
  final String recipientName, phone, province, city, addressLine;
  final String? postalCode, shippingMethod, trackingCode;
  final DateTime? createdAt;

  const CustomerOrder({
    required this.id, required this.orderNumber, required this.status,
    required this.paymentStatus, required this.total, required this.items,
    this.subtotal = 0, this.discountTotal = 0, this.shippingFee = 0,
    this.recipientName = '', this.phone = '', this.province = '',
    this.city = '', this.addressLine = '', this.postalCode,
    this.shippingMethod, this.trackingCode, this.createdAt,
  });

  bool get canCancel => status == 'pending_payment' &&
      (paymentStatus == 'unpaid' || paymentStatus == 'failed');

  factory CustomerOrder.fromJson(Map<String, dynamic> json) => CustomerOrder(
    id: (json['id'] as num).toInt(),
    orderNumber: json['order_number']?.toString() ?? '',
    status: json['status']?.toString() ?? '',
    paymentStatus: json['payment_status']?.toString() ?? '',
    total: (json['total'] as num?)?.toInt() ?? 0,
    subtotal: (json['subtotal'] as num?)?.toInt() ?? 0,
    discountTotal: (json['discount_total'] as num?)?.toInt() ?? 0,
    shippingFee: (json['shipping_fee'] as num?)?.toInt() ?? 0,
    recipientName: json['recipient_name']?.toString() ?? '',
    phone: json['recipient_phone']?.toString() ?? json['phone']?.toString() ?? '',
    province: json['province']?.toString() ?? '',
    city: json['city']?.toString() ?? '',
    addressLine: json['address_line']?.toString() ?? '',
    postalCode: json['postal_code']?.toString(),
    shippingMethod: json['shipping_method']?.toString(),
    trackingCode: json['tracking_code']?.toString(),
    createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
    items: (json['items'] as List? ?? const []).map((item) =>
      CustomerOrderItem.fromJson(Map<String, dynamic>.from(item as Map))).toList(),
  );
}
