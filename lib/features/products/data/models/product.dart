class ProductVariant {
  final int id;
  final String name;
  final int price;
  final int availableQuantity;
  final String? sku;

  const ProductVariant({
    required this.id,
    required this.name,
    required this.price,
    required this.availableQuantity,
    this.sku,
  });

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    return ProductVariant(
      id: (json['id'] as num).toInt(),
      name: json['name']?.toString() ?? 'مدل محصول',
      price: (json['price'] as num).toInt(),
      availableQuantity: (json['available_quantity'] as num?)?.toInt() ?? 0,
      sku: json['sku']?.toString(),
    );
  }
}

class Product {
  final int id;
  final String name;
  final String slug;
  final String? description;
  final List<ProductVariant> variants;
  final bool isActive;
  final int? _legacyPrice;
  final int? _legacyStock;

  const Product({
    required this.id,
    required this.name,
    required this.slug,
    required this.variants,
    required this.isActive,
    this.description,
    int? legacyPrice,
    int? legacyStock,
  }) : _legacyPrice = legacyPrice, _legacyStock = legacyStock;

  ProductVariant? get defaultVariant =>
      variants.isEmpty ? null : variants.first;

  int get price => defaultVariant?.price ?? _legacyPrice ?? 0;
  int get stock => variants.isEmpty
      ? (_legacyStock ?? 0)
      : variants.fold(0, (sum, variant) => sum + variant.availableQuantity);

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawVariants = json['variants'] as List? ?? const [];
    return Product(
      id: (json['id'] as num).toInt(),
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      description: json['description']?.toString(),
      isActive: json['is_active'] == true,
      legacyPrice: (json['price'] as num?)?.toInt(),
      legacyStock: (json['stock'] as num?)?.toInt(),
      variants: rawVariants
          .map((item) => ProductVariant.fromJson(
                Map<String, dynamic>.from(item as Map),
              ))
          .toList(),
    );
  }
}
