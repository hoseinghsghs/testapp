import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/persian_format.dart';
import '../../../Cart/presentation/cubit/cart_cubit.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../data/models/product.dart';
import '../cubit/product_cubit.dart';
import '../cubit/product_state.dart';

enum _StockFilter { all, available, unavailable }
enum _ProductSort { latest, priceLowToHigh, priceHighToLow, name }

extension on _ProductSort {
  String get apiValue {
    switch (this) {
      case _ProductSort.latest:
        return 'latest';
      case _ProductSort.priceLowToHigh:
        return 'price_asc';
      case _ProductSort.priceHighToLow:
        return 'price_desc';
      case _ProductSort.name:
        return 'name_asc';
    }
  }
}

class ProductPage extends StatefulWidget {
  const ProductPage({super.key});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _searchDebounce;
  String _searchQuery = '';
  _StockFilter _stockFilter = _StockFilter.all;
  _ProductSort _sort = _ProductSort.latest;
  int? _selectedCategoryId;
  int? _selectedBrandId;

  bool? get _inStockParameter {
    switch (_stockFilter) {
      case _StockFilter.all:
        return null;
      case _StockFilter.available:
        return true;
      case _StockFilter.unavailable:
        return false;
    }
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _fetchProducts();
    context.read<ProductCubit>().fetchCategories();
    context.read<ProductCubit>().fetchBrands();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 320) {
      context.read<ProductCubit>().loadMoreProducts();
    }
  }

  Future<void> _fetchProducts() {
    return context.read<ProductCubit>().fetchProducts(
          search: _searchQuery.trim(),
          sort: _sort.apiValue,
          inStock: _inStockParameter,
          categoryId: _selectedCategoryId,
          brandId: _selectedBrandId,
        );
  }

  void _onSearchChanged(String value) {
    setState(() => _searchQuery = value);
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 450), () {
      if (mounted) _fetchProducts();
    });
  }

  void _changeStockFilter(_StockFilter filter) {
    _searchDebounce?.cancel();
    setState(() => _stockFilter = filter);
    _fetchProducts();
  }

  void _changeSort(_ProductSort sort) {
    _searchDebounce?.cancel();
    setState(() => _sort = sort);
    _fetchProducts();
  }

  void _changeCategory(int? categoryId) {
    _searchDebounce?.cancel();
    setState(() => _selectedCategoryId = categoryId);
    _fetchProducts();
  }

  void _changeBrand(int? brandId) {
    _searchDebounce?.cancel();
    setState(() => _selectedBrandId = brandId);
    _fetchProducts();
  }

  void _clearFilters() {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _stockFilter = _StockFilter.all;
      _sort = _ProductSort.latest;
      _selectedCategoryId = null;
      _selectedBrandId = null;
    });
    _fetchProducts();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('فروشگاه من'),
        actions: [
          IconButton(
            tooltip: 'سبد خرید',
            onPressed: () => context.push('/cart'),
            icon: const Icon(Icons.shopping_bag_outlined),
          ),
          BlocBuilder<AuthCubit, AuthState>(
            builder: (context, authState) {
              final signedIn = authState.status == AuthStatus.authenticated;
              final restoring = authState.status == AuthStatus.initial ||
                  authState.status == AuthStatus.loading;
              return IconButton(
                tooltip: signedIn ? 'حساب کاربری' : 'ورود',
                onPressed: restoring
                    ? null
                    : () => context.push(signedIn ? '/account' : '/login'),
                icon: Icon(
                  signedIn ? Icons.person_outline : Icons.login_outlined,
                ),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<ProductCubit, ProductState>(
        builder: (context, state) {
          if (state.status == ProductStatus.loading &&
              state.products.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == ProductStatus.error && state.products.isEmpty) {
            return _EmptyState(
              icon: Icons.wifi_off_outlined,
              title: 'دریافت محصولات با مشکل روبه‌رو شد',
              message:
                  state.errorMessage ?? 'لطفاً اتصال اینترنت را بررسی کنید.',
              action: _fetchProducts,
              actionLabel: 'تلاش دوباره',
            );
          }

          return RefreshIndicator(
            onRefresh: _fetchProducts,
            child: CustomScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            gradient: LinearGradient(
                              begin: Alignment.topRight,
                              end: Alignment.bottomLeft,
                              colors: [colors.primary, colors.primaryContainer],
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'خریدی آسان و مطمئن',
                                style: textTheme.headlineSmall?.copyWith(
                                  color: colors.onPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'محصول موردنظرت را پیدا کن و با خیال راحت سفارش بده.',
                                style: textTheme.bodyMedium?.copyWith(
                                  color: colors.onPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: _searchController,
                          onChanged: _onSearchChanged,
                          textInputAction: TextInputAction.search,
                          onSubmitted: (_) {
                            _searchDebounce?.cancel();
                            _fetchProducts();
                          },
                          decoration: InputDecoration(
                            hintText: 'نام محصول، مدل یا کد کالا...',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _searchQuery.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'پاک کردن جست‌وجو',
                                    onPressed: () {
                                      _searchController.clear();
                                      _onSearchChanged('');
                                    },
                                    icon: const Icon(Icons.close),
                                  ),
                          ),
                        ),
                        if (state.categories.isNotEmpty) ...[
                          Text(
                            'دسته‌بندی‌ها',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _FilterChip(
                                  label: 'همه',
                                  selected: _selectedCategoryId == null,
                                  onSelected: () => _changeCategory(null),
                                ),
                                ...state.categories
                                    .expand((category) => [
                                          category,
                                          ...category.children,
                                        ])
                                    .map(
                                      (category) => Padding(
                                        padding:
                                            const EdgeInsetsDirectional.only(start: 8),
                                        child: _FilterChip(
                                          label: category.name,
                                          selected:
                                              _selectedCategoryId == category.id,
                                          onSelected: () =>
                                              _changeCategory(category.id),
                                        ),
                                      ),
                                    ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (state.brands.isNotEmpty) ...[
                          Text(
                            'برندها',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _FilterChip(
                                  label: 'همه برندها',
                                  selected: _selectedBrandId == null,
                                  onSelected: () => _changeBrand(null),
                                ),
                                ...state.brands.map(
                                  (brand) => Padding(
                                    padding:
                                        const EdgeInsetsDirectional.only(start: 8),
                                    child: _FilterChip(
                                      label: brand.name,
                                      selected: _selectedBrandId == brand.id,
                                      onSelected: () =>
                                          _changeBrand(brand.id),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _FilterChip(
                                label: 'همه',
                                selected: _stockFilter == _StockFilter.all,
                                onSelected: () =>
                                    _changeStockFilter(_StockFilter.all),
                              ),
                              const SizedBox(width: 8),
                              _FilterChip(
                                label: 'موجود',
                                selected:
                                    _stockFilter == _StockFilter.available,
                                onSelected: () => _changeStockFilter(
                                  _StockFilter.available,
                                ),
                              ),
                              const SizedBox(width: 8),
                              _FilterChip(
                                label: 'ناموجود',
                                selected:
                                    _stockFilter == _StockFilter.unavailable,
                                onSelected: () => _changeStockFilter(
                                  _StockFilter.unavailable,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'محصولات فروشگاه',
                                style: textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Text(
                              '${PersianFormat.number(state.totalCount)} کالا',
                              style: textTheme.bodySmall,
                            ),
                            const SizedBox(width: 8),
                            PopupMenuButton<_ProductSort>(
                              tooltip: 'مرتب‌سازی',
                              initialValue: _sort,
                              onSelected: _changeSort,
                              icon: const Icon(Icons.sort),
                              itemBuilder: (context) => const [
                                PopupMenuItem(
                                  value: _ProductSort.latest,
                                  child: Text('جدیدترین'),
                                ),
                                PopupMenuItem(
                                  value: _ProductSort.priceLowToHigh,
                                  child: Text('ارزان‌ترین'),
                                ),
                                PopupMenuItem(
                                  value: _ProductSort.priceHighToLow,
                                  child: Text('گران‌ترین'),
                                ),
                                PopupMenuItem(
                                  value: _ProductSort.name,
                                  child: Text('نام محصول'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (state.status == ProductStatus.loading)
                  const SliverToBoxAdapter(
                    child: LinearProgressIndicator(minHeight: 2),
                  ),
                if (state.products.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _EmptyState(
                      icon: Icons.search_off,
                      title: 'محصولی پیدا نشد',
                      message: _searchQuery.isNotEmpty
                          ? 'عبارت جست‌وجو یا فیلترها را تغییر بده.'
                          : 'در این بخش محصولی برای نمایش وجود ندارد.',
                      action: _searchQuery.isEmpty &&
                              _stockFilter == _StockFilter.all
                          ? null
                          : _clearFilters,
                      actionLabel: 'پاک کردن فیلترها',
                    ),
                  )
                else ...[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    sliver: SliverLayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.crossAxisExtent;
                        final columns =
                            width >= 900 ? 4 : width >= 600 ? 3 : 2;
                        return SliverGrid(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: columns,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: width < 360 ? 0.62 : 0.68,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final product = state.products[index];
                              return _ProductCard(
                                product: product,
                                onTap: () =>
                                    context.push('/details/${product.id}'),
                                onAdd: () {
                                  context
                                      .read<CartCubit>()
                                      .addToCart(product);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        '«${product.name}» به سبد خرید اضافه شد',
                                      ),
                                      action: SnackBarAction(
                                        label: 'سبد خرید',
                                        onPressed: () =>
                                            context.push('/cart'),
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                            childCount: state.products.length,
                          ),
                        );
                      },
                    ),
                  ),
                  if (state.isLoadingMore)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    ),
                  if (state.errorMessage != null && state.hasMore)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Center(
                          child: TextButton.icon(
                            onPressed: () => context
                                .read<ProductCubit>()
                                .loadMoreProducts(),
                            icon: const Icon(Icons.refresh),
                            label: const Text('بارگذاری بیشتر ناموفق بود؛ تلاش دوباره'),
                          ),
                        ),
                      ),
                    ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  const _ProductCard({
    required this.product,
    required this.onTap,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final hasStock = product.stock > 0;
    final canAddDirectly = product.variants.length == 1 &&
        product.variants.first.availableQuantity > 0;
    final prices = product.variants.map((variant) => variant.price).toList()
      ..sort();
    final minPrice = prices.isEmpty ? product.price : prices.first;
    final maxPrice = prices.isEmpty ? product.price : prices.last;
    final priceLabel = minPrice == maxPrice
        ? PersianFormat.toman(minPrice)
        : '${PersianFormat.toman(minPrice)} تا ${PersianFormat.toman(maxPrice)}';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: product.primaryImageUrl == null
                      ? Icon(
                          Icons.inventory_2_outlined,
                          size: 46,
                          color: colors.primary,
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.network(
                            product.primaryImageUrl!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              final total = progress.expectedTotalBytes;
                              return Center(
                                child: CircularProgressIndicator(
                                  value: total == null
                                      ? null
                                      : progress.cumulativeBytesLoaded / total,
                                  strokeWidth: 2,
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) => Icon(
                              Icons.broken_image_outlined,
                              size: 42,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                product.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  Icon(
                    hasStock
                        ? Icons.check_circle_outline
                        : Icons.remove_circle_outline,
                    size: 15,
                    color: hasStock ? colors.primary : colors.error,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    hasStock ? 'موجود' : 'ناموجود',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: hasStock ? colors.primary : colors.error,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              Text(
                priceLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonalIcon(
                  onPressed: !hasStock ? null : canAddDirectly ? onAdd : onTap,
                  icon: Icon(
                    canAddDirectly
                        ? Icons.add_shopping_cart
                        : Icons.tune,
                    size: 18,
                  ),
                  label: Text(
                    !hasStock
                        ? 'ناموجود'
                        : canAddDirectly
                            ? 'افزودن'
                            : 'انتخاب مدل',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final VoidCallback? action;
  final String actionLabel;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    this.actionLabel = 'تلاش دوباره',
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: colors.primary),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            if (action != null) ...[
              const SizedBox(height: 18),
              FilledButton(
                onPressed: action,
                child: Text(actionLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
