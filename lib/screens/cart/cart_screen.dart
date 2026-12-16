import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/formatters.dart';
import '../../providers/app_providers.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(cartProvider);
    final subtotal = ref.watch(cartSubtotalProvider);
    const delivery = 0;
    final total = subtotal + delivery;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: [
                const Expanded(child: Text('My Cart', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.navy))),
                if (items.isNotEmpty)
                  TextButton(onPressed: () => ref.read(cartProvider.notifier).clear(), child: const Text('Clear', style: TextStyle(color: AppColors.danger))),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? const _EmptyCart()
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      final item = items[i];
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: CachedNetworkImage(
                                imageUrl: item.product.imageUrl,
                                width: 84, height: 84, fit: BoxFit.cover,
                                placeholder: (_, __) => Container(width: 84, height: 84, color: const Color(0xFFF0F2F5)),
                                errorWidget: (_, __, ___) => Container(width: 84, height: 84, color: const Color(0xFFF0F2F5), child: const Icon(Icons.image_not_supported_outlined)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.product.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy)),
                                  const SizedBox(height: 4),
                                  Text(Formatters.rwf(item.product.price), style: const TextStyle(color: AppColors.orange, fontWeight: FontWeight.w600, fontSize: 13)),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      _SmallBtn(icon: Icons.remove_rounded, onTap: () => ref.read(cartProvider.notifier).decrement(item.product.id)),
                                      Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.w700))),
                                      _SmallBtn(icon: Icons.add_rounded, onTap: () => ref.read(cartProvider.notifier).increment(item.product.id)),
                                      const Spacer(),
                                      IconButton(
                                        onPressed: () => ref.read(cartProvider.notifier).remove(item.product.id),
                                        icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
                                        tooltip: 'Remove',
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          if (items.isNotEmpty)
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AppColors.border))),
              child: Column(
                children: [
                  _RowLine(label: 'Subtotal', value: Formatters.rwf(subtotal)),
                  const SizedBox(height: 6),
                  _RowLine(label: 'Delivery', value: delivery == 0 ? 'Free' : Formatters.rwf(delivery)),
                  const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider()),
                  _RowLine(label: 'Total', value: Formatters.rwf(total), bold: true),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () => context.push('/checkout'),
                      child: const Text('Proceed to Checkout'),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _RowLine extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  const _RowLine({required this.label, required this.value, this.bold = false});

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w500, fontSize: bold ? 16 : 14, color: bold ? AppColors.navy : AppColors.muted);
    final vstyle = TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w600, fontSize: bold ? 16 : 14, color: bold ? AppColors.orange : AppColors.navy);
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(label, style: style), Text(value, style: vstyle)]);
  }
}

class _SmallBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _SmallBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 30, height: 30,
        decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.border)),
        child: Icon(icon, size: 16, color: AppColors.navy),
      ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.shopping_bag_outlined, size: 84, color: AppColors.muted.withValues(alpha: 0.45)),
            const SizedBox(height: 18),
            const Text('Your cart is empty', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.navy)),
            const SizedBox(height: 8),
            const Text('Looks like you haven\'t added anything yet.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted)),
          ],
        ),
      ),
    );
  }
}
