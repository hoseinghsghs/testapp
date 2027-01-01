class CustomerOrderItem {
  final String productName;
  final String variantName;
  final int unitPrice;
  final int quantity;
  final int lineTotal;

  const CustomerOrderItem({
    required this.productName,
    required this.variantName,
    required this.unitPrice,
    required this.quantity,
    required this.lineTotal,
  });

  factory CustomerOrderItem.fromJson(Map<String, dynamic> json) => CustomerOrderItem(
        productName: json['product_name']?.toString() ?? '',
        variantName: json['variant_name']?.toString() ?? '',
        unitPrice: (json['unit_price'] as num).toInt(),
        quantity: (json['quantity'] as num).toInt(),
        lineTotal: (json['line_total'] as num).toInt(),
      );
}

class CustomerOrder {
  final int id;
  final String orderNumber;
  final String status;
  final String paymentStatus;
  final int total;
  final List<CustomerOrderItem> items;

  const CustomerOrder({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.paymentStatus,
    required this.total,
    required this.items,
  });

  factory CustomerOrder.fromJson(Map<String, dynamic> json) => CustomerOrder(
        id: (json['id'] as num).toInt(),
        orderNumber: json['order_number']?.toString() ?? '',
        status: json['status']?.toString() ?? '',
        paymentStatus: json['payment_status']?.toString() ?? '',
        total: (json['total'] as num).toInt(),
        items: (json['items'] as List? ?? const [])
            .map((item) => CustomerOrderItem.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ))
            .toList(),
      );
}
