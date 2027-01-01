import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/persian_format.dart';

import '../../../Cart/presentation/cubit/cart_cubit.dart';
import '../../data/models/product.dart';
import '../cubit/product_cubit.dart';
import '../cubit/product_state.dart';

class ProductDetailsPage extends StatefulWidget {
  final int productid;
  const ProductDetailsPage({super.key, required this.productid});

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  int? _selectedVariantId;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('جزئیات محصول')),
        body: BlocBuilder<ProductCubit, ProductState>(
          builder: (context, state) {
            Product? product;
            for (final item in state.products) {
              if (item.id == widget.productid) { product = item; break; }
            }
            final currentProduct = product;
            if (currentProduct == null) return const Center(child: Text('محصول یافت نشد'));
            if (currentProduct.variants.isEmpty) {
              return const Center(child: Text('برای این محصول تنوع قابل خریدی ثبت نشده است.'));
            }
            final selected = currentProduct.variants.firstWhere(
              (variant) => variant.id == _selectedVariantId,
              orElse: () => currentProduct.variants.first,
            );
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (selected.primaryImageUrl != null ||
                    currentProduct.primaryImageUrl != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.network(
                      selected.primaryImageUrl ??
                          currentProduct.primaryImageUrl!,
                      height: 260,
                      width: double.infinity,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 220,
                        color: Theme.of(context).colorScheme.surfaceContainerHighest,
                        child: const Icon(Icons.broken_image_outlined, size: 48),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
                Text(currentProduct.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                if (currentProduct.description?.isNotEmpty == true) ...[
                  const SizedBox(height: 12),
                  Text(currentProduct.description!),
                ],
                const SizedBox(height: 24),
                const Text('انتخاب مدل محصول', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  value: selected.id,
                  decoration: const InputDecoration(border: OutlineInputBorder()),
                  items: currentProduct.variants.map((variant) => DropdownMenuItem(
                    value: variant.id,
                    child: Text('${variant.name} • ${PersianFormat.toman(variant.price)}'),
                  )).toList(),
                  onChanged: (value) => setState(() => _selectedVariantId = value),
                ),
                const SizedBox(height: 16),
                Text('قیمت: ${PersianFormat.toman(selected.price)}', style: const TextStyle(fontSize: 18)),
                Text('موجودی قابل فروش: ${PersianFormat.number(selected.availableQuantity)} عدد'),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: selected.availableQuantity < 1 ? null : () {
                    context.read<CartCubit>().addToCart(currentProduct, variant: selected);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('«${currentProduct.name}» به سبد خرید اضافه شد')),
                    );
                  },
                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text('افزودن به سبد خرید'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () => context.push('/cart'),
                  child: const Text('مشاهده سبد خرید'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
