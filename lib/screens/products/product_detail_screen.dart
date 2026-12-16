import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/formatters.dart';
import '../../providers/app_providers.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int qty = 1;

  @override
  Widget build(BuildContext context) {
    final product = ref.watch(productByIdProvider(widget.productId));
    if (product == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Product not found')),
      );
    }
    final isFav = ref.watch(favoritesProvider).contains(product.id);
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 360,
            pinned: true,
            backgroundColor: Colors.white,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: Colors.white,
                child: IconButton(icon: const Icon(Icons.arrow_back_rounded, color: AppColors.navy), onPressed: () => context.pop()),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: IconButton(
                    icon: Icon(isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: isFav ? Colors.redAccent : AppColors.navy),
                    onPressed: () => ref.read(favoritesProvider.notifier).toggle(product.id),
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'product-${product.id}',
                child: CachedNetworkImage(
                  imageUrl: product.imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(color: const Color(0xFFF0F2F5)),
                  errorWidget: (_, __, ___) => Container(color: const Color(0xFFF0F2F5), child: const Icon(Icons.image_not_supported_outlined, size: 48, color: AppColors.muted)),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
                        child: Text(product.category, style: const TextStyle(fontSize: 12, color: AppColors.navy, fontWeight: FontWeight.w600)),
                      ),
                      const Spacer(),
                      const Icon(Icons.star_rounded, color: Color(0xFFFFB800), size: 20),
                      const SizedBox(width: 4),
                      const Text('4.8', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.navy)),
                      const SizedBox(width: 4),
                      const Text('(124)', style: TextStyle(color: AppColors.muted, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(product.name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.navy, height: 1.2)),
                  const SizedBox(height: 10),
                  Text(Formatters.rwf(product.price), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.orange)),
                  const SizedBox(height: 20),
                  const Text('Description', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.navy)),
                  const SizedBox(height: 8),
                  Text(product.description, style: const TextStyle(fontSize: 14, color: AppColors.muted, height: 1.7)),
                  const SizedBox(height: 24),
                  const Text('Quantity', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.navy)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _QtyButton(icon: Icons.remove_rounded, onTap: () { if (qty > 1) setState(() => qty--); }),
                      Container(
                        width: 56,
                        alignment: Alignment.center,
                        child: Text('$qty', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.navy)),
                      ),
                      _QtyButton(icon: Icons.add_rounded, onTap: () => setState(() => qty++)),
                      const Spacer(),
                      Text('Total: ${Formatters.rwf(product.price * qty)}', style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.navy)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: SizedBox(
            height: 54,
            child: ElevatedButton.icon(
              onPressed: () {
                ref.read(cartProvider.notifier).add(product, qty: qty);
                ScaffoldMessenger.of(context).clearSnackBars();
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('${product.name} added to cart'),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: AppColors.navy,
                  action: SnackBarAction(label: 'VIEW CART', textColor: AppColors.orange, onPressed: () => context.go('/home')),
                ));
              },
              icon: const Icon(Icons.shopping_bag_outlined),
              label: const Text('Add to Cart'),
            ),
          ),
        ),
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QtyButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
        child: Icon(icon, color: AppColors.navy),
      ),
    );
  }
}
