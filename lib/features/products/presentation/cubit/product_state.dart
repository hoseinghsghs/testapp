import '../../data/models/product.dart';
import '../../data/models/product_category.dart';
import '../../data/models/product_brand.dart';

// وضعیت‌های مختلف دریافت محصولات
enum ProductStatus { initial, loading, success, error }

// اطلاعات محصولات و وضعیت صفحه‌بندی
class ProductState {
  final ProductStatus status;
  final String? errorMessage;
  final List<Product> products;
  final int totalCount;
  final int currentPage;
  final int lastPage;
  final bool isLoadingMore;
  final List<ProductCategory> categories;
  final List<ProductBrand> brands;

  const ProductState({
    this.status = ProductStatus.initial,
    this.errorMessage,
    this.products = const [],
    this.totalCount = 0,
    this.currentPage = 1,
    this.lastPage = 1,
    this.isLoadingMore = false,
    this.categories = const [],
    this.brands = const [],
  });

  bool get hasMore => currentPage < lastPage;

  ProductState copyWith({
    ProductStatus? status,
    String? errorMessage,
    List<Product>? products,
    int? totalCount,
    int? currentPage,
    int? lastPage,
    bool? isLoadingMore,
    List<ProductCategory>? categories,
    List<ProductBrand>? brands,
    bool clearErrorMessage = false,
  }) {
    return ProductState(
      status: status ?? this.status,
      errorMessage:
          clearErrorMessage ? null : errorMessage ?? this.errorMessage,
      products: products ?? this.products,
      totalCount: totalCount ?? this.totalCount,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      categories: categories ?? this.categories,
      brands: brands ?? this.brands,
    );
  }
}
