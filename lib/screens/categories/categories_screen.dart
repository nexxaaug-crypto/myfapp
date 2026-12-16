import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/app_providers.dart';
import '../../widgets/product_card.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedCategoryProvider);
    final products = ref.watch(filteredProductsProvider);
    final query = ref.watch(searchQueryProvider);

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Categories', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.navy)),
                const SizedBox(height: 4),
                const Text('Browse by category', style: TextStyle(color: AppColors.muted)),
                const SizedBox(height: 14),
                TextField(
                  onChanged: (v) => ref.read(searchQueryProvider.notifier).state = v,
                  decoration: InputDecoration(
                    hintText: 'Search in products...',
                    prefixIcon: const Icon(Icons.search_rounded, color: AppColors.muted),
                    suffixIcon: query.isNotEmpty
                        ? IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => ref.read(searchQueryProvider.notifier).state = '')
                        : null,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 42,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: AppConstants.categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final cat = AppConstants.categories[i];
                      final isSel = cat == selected;
                      return ChoiceChip(
                        label: Text(cat),
                        selected: isSel,
                        onSelected: (_) => ref.read(selectedCategoryProvider.notifier).state = cat,
                        labelStyle: TextStyle(color: isSel ? Colors.white : AppColors.navy, fontWeight: FontWeight.w600),
                        selectedColor: AppColors.navy,
                        backgroundColor: Colors.white,
                        showCheckmark: false,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text('${products.length} products', style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w500)),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: products.isEmpty
                ? const _EmptyCategory()
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    itemCount: products.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, mainAxisSpacing: 14, crossAxisSpacing: 14, childAspectRatio: 0.68,
                    ),
                    itemBuilder: (context, i) => ProductCard(product: products[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCategory extends StatelessWidget {
  const _EmptyCategory();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inventory_2_outlined, size: 72, color: AppColors.muted.withValues(alpha: 0.5)),
          const SizedBox(height: 16),
          const Text('No products here', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.navy)),
          const SizedBox(height: 6),
          const Text('Try another category or search term.', style: TextStyle(color: AppColors.muted)),
        ],
      ),
    );
  }
}
