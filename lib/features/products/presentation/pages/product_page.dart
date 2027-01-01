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
enum _ProductSort { newest, priceLowToHigh, priceHighToLow, name }

class ProductPage extends StatefulWidget {
  const ProductPage({super.key});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  _StockFilter _stockFilter = _StockFilter.all;
  _ProductSort _sort = _ProductSort.newest;

  @override
  void initState() {
    super.initState();
    context.read<ProductCubit>().fetchProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _normalize(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll('ي', 'ی')
        .replaceAll('ك', 'ک')
        .replaceAll('‌', ' ')
        .replaceAllMapped(RegExp(r'[۰-۹]'), (match) =>
            '۰۱۲۳۴۵۶۷۸۹'.indexOf(match[0]!).toString())
        .replaceAllMapped(RegExp(r'[٠-٩]'), (match) =>
            '٠١٢٣٤٥٦٧٨٩'.indexOf(match[0]!).toString());
  }

  int _lowestPrice(Product product) {
    if (product.variants.isEmpty) return product.price;
    return product.variants
        .map((variant) => variant.price)
        .reduce((a, b) => a < b ? a : b);
  }

  List<Product> _filteredProducts(List<Product> source) {
    final query = _normalize(_searchQuery);
    final products = source.where((product) {
      final searchable = _normalize([
        product.name,
        product.description ?? '',
        ...product.variants.map((variant) => variant.name),
        ...product.variants.map((variant) => variant.sku ?? ''),
      ].join(' '));

      final matchesSearch = query.isEmpty || searchable.contains(query);
      final matchesStock = switch (_stockFilter) {
        _StockFilter.all => true,
        _StockFilter.available => product.stock > 0,
        _StockFilter.unavailable => product.stock < 1,
      };

      return product.isActive && matchesSearch && matchesStock;
    }).toList();

    switch (_sort) {
      case _ProductSort.newest:
        break;
      case _ProductSort.priceLowToHigh:
        products.sort((a, b) => _lowestPrice(a).compareTo(_lowestPrice(b)));
        break;
      case _ProductSort.priceHighToLow:
        products.sort((a, b) => _lowestPrice(b).compareTo(_lowestPrice(a)));
        break;
      case _ProductSort.name:
        products.sort((a, b) => a.name.compareTo(b.name));
        break;
    }

    return products;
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
              action: () => context.read<ProductCubit>().fetchProducts(),
            );
          }

          final products = _filteredProducts(state.products);

          return RefreshIndicator(
            onRefresh: () => context.read<ProductCubit>().fetchProducts(),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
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
                          onChanged: (value) =>
                              setState(() => _searchQuery = value),
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            hintText: 'نام محصول، مدل یا کد کالا...',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _searchQuery.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'پاک کردن جست‌وجو',
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() => _searchQuery = '');
                                    },
                                    icon: const Icon(Icons.close),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _FilterChip(
                                label: 'همه',
                                selected: _stockFilter == _StockFilter.all,
                                onSelected: () => setState(
                                  () => _stockFilter = _StockFilter.all,
                                ),
                              ),
                              const SizedBox(width: 8),
                              _FilterChip(
                                label: 'موجود',
                                selected:
                                    _stockFilter == _StockFilter.available,
                                onSelected: () => setState(
                                  () => _stockFilter = _StockFilter.available,
                                ),
                              ),
                              const SizedBox(width: 8),
                              _FilterChip(
                                label: 'ناموجود',
                                selected:
                                    _stockFilter == _StockFilter.unavailable,
                                onSelected: () => setState(
                                  () => _stockFilter = _StockFilter.unavailable,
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
                              '${PersianFormat.number(products.length)} کالا',
                              style: textTheme.bodySmall,
                            ),
                            const SizedBox(width: 8),
                            PopupMenuButton<_ProductSort>(
                              tooltip: 'مرتب‌سازی',
                              initialValue: _sort,
                              onSelected: (value) =>
                                  setState(() => _sort = value),
                              icon: const Icon(Icons.sort),
                              itemBuilder: (context) => const [
                                PopupMenuItem(
                                  value: _ProductSort.newest,
                                  child: Text('ترتیب فروشگاه'),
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
                if (products.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _EmptyState(
                      icon: Icons.search_off,
                      title: 'محصولی پیدا نشد',
                      message: _searchQuery.isNotEmpty
                          ? 'عبارت جست‌وجو یا فیلترها را تغییر بده.'
                          : 'در این دسته‌بندی محصولی برای نمایش وجود ندارد.',
                      action: _searchQuery.isEmpty &&
                              _stockFilter == _StockFilter.all
                          ? null
                          : () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                                _stockFilter = _StockFilter.all;
                                _sort = _ProductSort.newest;
                              });
                            },
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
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
                              final product = products[index];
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
                            childCount: products.length,
                          ),
                        );
                      },
                    ),
                  ),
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
                  onPressed: canAddDirectly ? onAdd : hasStock ? onTap : null,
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

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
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
                child: const Text('پاک کردن فیلترها'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
