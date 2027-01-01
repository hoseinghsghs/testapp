import '../../../../core/network/api_client.dart';
import '../models/product.dart';
import '../models/product_category.dart';

class ProductPageResult {
  final List<Product> products;
  final int currentPage;
  final int lastPage;
  final int totalCount;

  const ProductPageResult({
    required this.products,
    required this.currentPage,
    required this.lastPage,
    required this.totalCount,
  });
}

class ProductRepository {
  final ApiClient apiClient;

  ProductRepository(this.apiClient);

  Future<List<ProductCategory>> getCategories() async {
    final response = await apiClient.get('/categories');
    final body = Map<String, dynamic>.from(response.data as Map);
    final rows = body['data'] is List ? body['data'] as List : const [];
    return rows
        .map((item) => ProductCategory.fromJson(
              Map<String, dynamic>.from(item as Map),
            ))
        .toList();
  }

  Future<Product> getProductById(int id) async {
    final response = await apiClient.get('/products/$id');
    final body = Map<String, dynamic>.from(response.data as Map);
    final rawProduct = body['data'] is Map ? body['data'] : body;
    return Product.fromJson(Map<String, dynamic>.from(rawProduct as Map));
  }

  Future<ProductPageResult> getProducts({
    int page = 1,
    String? search,
    String sort = 'latest',
    bool? inStock,
    int? categoryId,
    int perPage = 12,
  }) async {
    final query = <String, dynamic>{
      'page': page,
      'per_page': perPage,
      'sort': sort,
    };

    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }
    if (inStock != null) {
      query['in_stock'] = inStock ? 1 : 0;
    }
    if (categoryId != null) {
      query['category_id'] = categoryId;
    }

    final response = await apiClient.get(
      '/products',
      queryParameters: query,
    );
    final body = Map<String, dynamic>.from(response.data as Map);
    final rows = body['data'] is List ? body['data'] as List : const [];

    final meta = body['meta'] is Map
        ? Map<String, dynamic>.from(body['meta'] as Map)
        : <String, dynamic>{};

    final products = rows
        .map((item) => Product.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();

    return ProductPageResult(
      products: products,
      currentPage: (meta['current_page'] as num?)?.toInt() ?? page,
      lastPage: (meta['last_page'] as num?)?.toInt() ?? page,
      totalCount: (meta['total'] as num?)?.toInt() ?? products.length,
    );
  }
}
