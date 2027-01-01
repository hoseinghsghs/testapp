class CustomerAddress {
  final int id;
  final String? title;
  final String recipientName;
  final String phone;
  final String province;
  final String city;
  final String addressLine;
  final String? postalCode;
  final bool isDefault;

  const CustomerAddress({
    required this.id,
    required this.recipientName,
    required this.phone,
    required this.province,
    required this.city,
    required this.addressLine,
    required this.isDefault,
    this.title,
    this.postalCode,
  });

  factory CustomerAddress.fromJson(Map<String, dynamic> json) => CustomerAddress(
        id: (json['id'] as num).toInt(),
        title: json['title']?.toString(),
        recipientName: json['recipient_name']?.toString() ?? '',
        phone: json['phone']?.toString() ?? '',
        province: json['province']?.toString() ?? '',
        city: json['city']?.toString() ?? '',
        addressLine: json['address_line']?.toString() ?? '',
        postalCode: json['postal_code']?.toString(),
        isDefault: json['is_default'] == true || json['is_default'] == 1,
      );
}
