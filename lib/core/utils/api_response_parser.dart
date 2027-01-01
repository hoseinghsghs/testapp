/// استخراج ردیف‌ها از پاسخ ساده یا صفحه‌بندی‌شده API.
List<Map<String, dynamic>> extractApiRows(dynamic responseData) {
  dynamic payload = responseData;

  if (payload is Map && payload['data'] != null) {
    payload = payload['data'];
  }

  if (payload is Map && payload['data'] != null) {
    payload = payload['data'];
  }

  if (payload is! List) return const [];

  return payload
      .whereType<Map>()
      .map((row) => Map<String, dynamic>.from(row))
      .toList(growable: false);
}
