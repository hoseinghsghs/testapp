class ProductImage {
  final String url;
  final String? altText;
  final bool isPrimary;

  const ProductImage({
    required this.url,
    this.altText,
    this.isPrimary = false,
  });

  factory ProductImage.fromJson(Map<String, dynamic> json) {
    return ProductImage(
      url: json['url']?.toString() ?? '',
      altText: json['alt_text']?.toString(),
      isPrimary: json['is_primary'] == true,
    );
  }
}

class ProductVariant {
  final int id;
  final String name;
  final int price;
  final int availableQuantity;
  final String? sku;
  final List<ProductImage> images;

  const ProductVariant({
    required this.id,
    required this.name,
    required this.price,
    required this.availableQuantity,
    this.sku,
    this.images = const [],
  });

  String? get primaryImageUrl => _primaryImage(images);

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    return ProductVariant(
      id: (json['id'] as num).toInt(),
      name: json['name']?.toString() ?? 'مدل محصول',
      price: (json['price'] as num).toInt(),
      availableQuantity: (json['available_quantity'] as num?)?.toInt() ?? 0,
      sku: json['sku']?.toString(),
      images: _parseImages(json['images']),
    );
  }
}

class Product {
  final int id;
  final String name;
  final String slug;
  final String? description;
  final String? brandName;
  final String? categoryName;
  final List<ProductVariant> variants;
  final List<ProductImage> images;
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
    this.brandName,
    this.categoryName,
    this.images = const [],
    int? legacyPrice,
    int? legacyStock,
  }) : _legacyPrice = legacyPrice, _legacyStock = legacyStock;

  ProductVariant? get defaultVariant =>
      variants.isEmpty ? null : variants.first;

  int get price => defaultVariant?.price ?? _legacyPrice ?? 0;

  int get stock => variants.isEmpty
      ? (_legacyStock ?? 0)
      : variants.fold(0, (sum, variant) => sum + variant.availableQuantity);

  String? get primaryImageUrl =>
      _primaryImage(images) ?? defaultVariant?.primaryImageUrl;

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawVariants = json['variants'] as List? ?? const [];
    final rawPrice = json['price'];
    final price = rawPrice is Map
        ? (rawPrice['min'] as num?)?.toInt()
        : (rawPrice as num?)?.toInt();

    return Product(
      id: (json['id'] as num).toInt(),
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      description: json['description']?.toString() ??
          json['short_description']?.toString(),
      brandName: json['brand'] is Map
          ? (json['brand']['name']?.toString())
          : null,
      categoryName: json['category'] is Map
          ? (json['category']['name']?.toString())
          : null,
      isActive: json['is_active'] == true,
      legacyPrice: price,
      legacyStock: (json['available_quantity'] as num?)?.toInt() ??
          (json['stock'] as num?)?.toInt(),
      images: _parseImages(json['images']),
      variants: rawVariants
          .map((item) => ProductVariant.fromJson(
                Map<String, dynamic>.from(item as Map),
              ))
          .toList(),
    );
  }
}

List<ProductImage> _parseImages(dynamic raw) {
  if (raw is! List) return const [];
  return raw
      .whereType<Map>()
      .map((item) => ProductImage.fromJson(Map<String, dynamic>.from(item)))
      .where((image) => image.url.isNotEmpty)
      .toList();
}

String? _primaryImage(List<ProductImage> images) {
  if (images.isEmpty) return null;
  return images.firstWhere(
    (image) => image.isPrimary,
    orElse: () => images.first,
  ).url;
}
