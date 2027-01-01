class ProductBrand {
  final int id;
  final String name;
  final String slug;

  const ProductBrand({
    required this.id,
    required this.name,
    required this.slug,
  });

  factory ProductBrand.fromJson(Map<String, dynamic> json) {
    return ProductBrand(
      id: (json['id'] as num).toInt(),
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
    );
  }
}
