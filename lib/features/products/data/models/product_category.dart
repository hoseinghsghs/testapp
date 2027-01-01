class ProductCategory {
  final int id;
  final String name;
  final String slug;
  final List<ProductCategory> children;

  const ProductCategory({
    required this.id,
    required this.name,
    required this.slug,
    this.children = const [],
  });

  factory ProductCategory.fromJson(Map<String, dynamic> json) {
    final rawChildren = json['children'] as List? ?? const [];
    return ProductCategory(
      id: (json['id'] as num).toInt(),
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      children: rawChildren
          .map((item) => ProductCategory.fromJson(
                Map<String, dynamic>.from(item as Map),
              ))
          .toList(),
    );
  }
}
