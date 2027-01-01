import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/product.dart';
import '../../data/repositories/product_repository.dart';
import 'product_state.dart';

class ProductCubit extends Cubit<ProductState> {
  final ProductRepository repository;

  String _search = '';
  String _sort = 'latest';
  bool? _inStock;
  int? _categoryId;
  int? _brandId;
  int _requestSequence = 0;

  ProductCubit(this.repository) : super(const ProductState());

  Future<Product> getProductById(int id) => repository.getProductById(id);

  Future<void> fetchBrands() async {
    try {
      final brands = await repository.getBrands();
      if (!isClosed) emit(state.copyWith(brands: brands));
    } catch (_) {
      // خطای برندها نباید دریافت محصولات را متوقف کند.
    }
  }

  Future<void> fetchCategories() async {
    try {
      final categories = await repository.getCategories();
      if (!isClosed) emit(state.copyWith(categories: categories));
    } catch (_) {
      // خطای دسته‌بندی نباید دریافت محصولات را متوقف کند.
    }
  }

  Future<void> fetchProducts({
    String? search,
    String? sort,
    bool? inStock,
    int? categoryId,
    int? brandId,
  }) async {
    _search = search ?? _search;
    _sort = sort ?? _sort;
    _inStock = inStock;
    _categoryId = categoryId;
    _brandId = brandId;
    final requestId = ++_requestSequence;

    emit(
      state.copyWith(
        status: ProductStatus.loading,
        products: const [],
        totalCount: 0,
        currentPage: 1,
        lastPage: 1,
        isLoadingMore: false,
        clearErrorMessage: true,
      ),
    );

    try {
      final result = await repository.getProducts(
        page: 1,
        search: _search,
        sort: _sort,
        inStock: _inStock,
        categoryId: _categoryId,
        brandId: _brandId,
      );

      if (isClosed || requestId != _requestSequence) return;

      emit(
        state.copyWith(
          status: ProductStatus.success,
          products: result.products,
          totalCount: result.totalCount,
          currentPage: result.currentPage,
          lastPage: result.lastPage,
          isLoadingMore: false,
          clearErrorMessage: true,
        ),
      );
    } catch (error) {
      if (isClosed || requestId != _requestSequence) return;
      emit(
        state.copyWith(
          status: ProductStatus.error,
          products: const [],
          isLoadingMore: false,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> loadMoreProducts() async {
    if (state.status != ProductStatus.success ||
        state.isLoadingMore ||
        !state.hasMore) {
      return;
    }

    final requestId = _requestSequence;
    final nextPage = state.currentPage + 1;
    emit(state.copyWith(isLoadingMore: true, clearErrorMessage: true));

    try {
      final result = await repository.getProducts(
        page: nextPage,
        search: _search,
        sort: _sort,
        inStock: _inStock,
        categoryId: _categoryId,
        brandId: _brandId,
      );

      if (isClosed || requestId != _requestSequence) return;

      final existingIds = state.products.map((product) => product.id).toSet();
      final newProducts = result.products
          .where((product) => !existingIds.contains(product.id))
          .toList();

      emit(
        state.copyWith(
          status: ProductStatus.success,
          products: [...state.products, ...newProducts],
          totalCount: result.totalCount,
          currentPage: result.currentPage,
          lastPage: result.lastPage,
          isLoadingMore: false,
          clearErrorMessage: true,
        ),
      );
    } catch (error) {
      if (isClosed || requestId != _requestSequence) return;
      emit(
        state.copyWith(
          isLoadingMore: false,
          errorMessage: error.toString(),
        ),
      );
    }
  }
}
