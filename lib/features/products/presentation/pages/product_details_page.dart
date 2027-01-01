import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/persian_format.dart';
import '../../../Cart/presentation/cubit/cart_cubit.dart';
import '../../data/models/product.dart';
import '../cubit/product_cubit.dart';

class ProductDetailsPage extends StatefulWidget {
  final int productid;

  const ProductDetailsPage({super.key, required this.productid});

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  int? _selectedVariantId;
  int _selectedImageIndex = 0;
  late final PageController _imageController;
  late Future<Product> _productFuture;

  @override
  void initState() {
    super.initState();
    _imageController = PageController();
    _productFuture = _loadProduct();
  }

  Future<Product> _loadProduct() {
    final cubit = context.read<ProductCubit>();
    for (final product in cubit.state.products) {
      if (product.id == widget.productid) return Future.value(product);
    }
    return cubit.getProductById(widget.productid);
  }

  @override
  void dispose() {
    _imageController.dispose();
    super.dispose();
  }

  List<ProductImage> _gallery(Product product, ProductVariant variant) {
    final images = variant.images.isNotEmpty ? variant.images : product.images;
    if (images.isNotEmpty) return images;
    final fallback = variant.primaryImageUrl ?? product.primaryImageUrl;
    if (fallback == null) return const [];
    return [ProductImage(url: fallback, isPrimary: true)];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('جزئیات محصول'),
        actions: [
          IconButton(
            tooltip: 'سبد خرید',
            onPressed: () => context.push('/cart'),
            icon: const Icon(Icons.shopping_bag_outlined),
          ),
        ],
      ),
      body: FutureBuilder<Product>(
        future: _productFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.inventory_2_outlined, size: 52),
                    const SizedBox(height: 12),
                    const Text('دریافت اطلاعات محصول با مشکل روبه‌رو شد.'),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () {
                        setState(() => _productFuture = _loadProduct());
                      },
                      child: const Text('تلاش دوباره'),
                    ),
                  ],
                ),
              ),
            );
          }

          final product = snapshot.data!;
          if (product.variants.isEmpty) {
            return const Center(
              child: Text('برای این محصول مدل قابل خریدی ثبت نشده است.'),
            );
          }

          final selected = product.variants.firstWhere(
            (variant) => variant.id == _selectedVariantId,
            orElse: () => product.variants.first,
          );
          final images = _gallery(product, selected);
          final hasStock = selected.availableQuantity > 0;
          final imageIndex = images.isEmpty
              ? 0
              : _selectedImageIndex.clamp(0, images.length - 1).toInt();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: [
              _ProductGallery(
                images: images,
                controller: _imageController,
                selectedIndex: imageIndex,
                onPageChanged: (index) =>
                    setState(() => _selectedImageIndex = index),
                onThumbnailTap: (index) {
                  setState(() => _selectedImageIndex = index);
                  _imageController.animateToPage(
                    index,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOut,
                  );
                },
              ),
              const SizedBox(height: 22),
              Text(
                product.name,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (product.brandName != null || product.categoryName != null) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (product.brandName != null)
                      Chip(
                        avatar: const Icon(Icons.verified_outlined, size: 16),
                        label: Text(product.brandName!),
                        visualDensity: VisualDensity.compact,
                      ),
                    if (product.categoryName != null)
                      Chip(
                        avatar: const Icon(Icons.category_outlined, size: 16),
                        label: Text(product.categoryName!),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
              ],
              if (product.description?.isNotEmpty == true) ...[
                const SizedBox(height: 10),
                Text(
                  product.description!,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.8,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Text(
                'انتخاب مدل',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<int>(
                key: ValueKey(selected.id),
                initialValue: selected.id,
                isExpanded: true,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.tune),
                  hintText: 'مدل موردنظر را انتخاب کنید',
                ),
                items: product.variants
                    .map(
                      (variant) => DropdownMenuItem(
                        value: variant.id,
                        child: Text(
                          '${variant.name} • ${PersianFormat.toman(variant.price)}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedVariantId = value;
                    _selectedImageIndex = 0;
                  });
                  if (_imageController.hasClients) {
                    _imageController.jumpToPage(0);
                  }
                },
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: colors.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      PersianFormat.toman(selected.price),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(
                          hasStock
                              ? Icons.check_circle_outline
                              : Icons.remove_circle_outline,
                          size: 20,
                          color: hasStock ? colors.primary : colors.error,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          hasStock
                              ? 'موجود • ${PersianFormat.number(selected.availableQuantity)} عدد'
                              : 'فعلاً ناموجود',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: hasStock ? colors.primary : colors.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    if (selected.sku?.isNotEmpty == true) ...[
                      const SizedBox(height: 8),
                      Text(
                        'کد کالا: ${selected.sku}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: !hasStock
                    ? null
                    : () {
                        context
                            .read<CartCubit>()
                            .addToCart(product, variant: selected);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '«${product.name}» به سبد خرید اضافه شد',
                            ),
                            action: SnackBarAction(
                              label: 'مشاهده سبد',
                              onPressed: () => context.push('/cart'),
                            ),
                          ),
                        );
                      },
                icon: const Icon(Icons.add_shopping_cart),
                label: const Text('افزودن به سبد خرید'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => context.push('/cart'),
                icon: const Icon(Icons.shopping_bag_outlined),
                label: const Text('مشاهده سبد خرید'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProductGallery extends StatelessWidget {
  final List<ProductImage> images;
  final PageController controller;
  final int selectedIndex;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onThumbnailTap;

  const _ProductGallery({
    required this.images,
    required this.controller,
    required this.selectedIndex,
    required this.onPageChanged,
    required this.onThumbnailTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    if (images.isEmpty) {
      return Container(
        height: 280,
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Icon(
          Icons.image_not_supported_outlined,
          size: 64,
          color: colors.onSurfaceVariant,
        ),
      );
    }

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: SizedBox(
            height: 280,
            child: PageView.builder(
              controller: controller,
              itemCount: images.length,
              onPageChanged: onPageChanged,
              itemBuilder: (context, index) => Container(
                color: colors.surfaceContainerLowest,
                alignment: Alignment.center,
                child: Image.network(
                  images[index].url,
                  fit: BoxFit.contain,
                  width: double.infinity,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) => Icon(
                    Icons.broken_image_outlined,
                    size: 56,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (images.length > 1) ...[
          const SizedBox(height: 12),
          SizedBox(
            height: 66,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final selected = index == selectedIndex;
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => onThumbnailTap(index),
                  child: Container(
                    width: 66,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected ? colors.primary : colors.outlineVariant,
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: Image.network(
                        images[index].url,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Icon(
                          Icons.image_not_supported_outlined,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}
