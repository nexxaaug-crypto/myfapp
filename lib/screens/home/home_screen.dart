import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/formatters.dart';
import '../../providers/app_providers.dart';
import '../../widgets/product_card.dart';
import '../../widgets/section_header.dart';

class HomeScreen extends ConsumerWidget {
  final VoidCallback onSeeCategories;
  const HomeScreen({super.key, required this.onSeeCategories});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final featured = ref.watch(featuredProductsProvider);
    final popular = ref.watch(popularProductsProvider);
    final query = ref.watch(searchQueryProvider);
    final filtered = ref.watch(filteredProductsProvider);
    final isSearching = query.trim().isNotEmpty;

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(12)),
                        child: const Center(child: Text('M', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 22))),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('MyShop', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.navy)),
                            Text('Find what you love', style: TextStyle(fontSize: 12, color: AppColors.muted)),
                          ],
                        ),
                      ),
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                        child: const Icon(Icons.notifications_none_rounded, color: AppColors.navy),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _SearchBar(
                    value: query,
                    onChanged: (v) => ref.read(searchQueryProvider.notifier).state = v,
                  ),
                ],
              ),
            ),
          ),
          if (isSearching) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                child: Text('Results for "$query"', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.navy)),
              ),
            ),
            if (filtered.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: _EmptySearch(),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => ProductCard(product: filtered[i]),
                    childCount: filtered.length,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, mainAxisSpacing: 14, crossAxisSpacing: 14, childAspectRatio: 0.68,
                  ),
                ),
              ),
          ] else ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: _PromoBanner(onTap: onSeeCategories),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(title: 'Categories', action: 'See all', onAction: onSeeCategories),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 44,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: AppConstants.categories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (context, i) {
                          final cat = AppConstants.categories[i];
                          final icons = {
                            'All': Icons.apps_rounded,
                            'Electronics': Icons.devices_rounded,
                            'Fashion': Icons.checkroom_rounded,
                            'Home & Living': Icons.chair_rounded,
                            'Beauty': Icons.spa_rounded,
                            'Accessories': Icons.watch_rounded,
                          };
                          return ActionChip(
                            avatar: Icon(icons[cat] ?? Icons.circle, size: 18, color: AppColors.navy),
                            label: Text(cat),
                            onPressed: () {
                              ref.read(selectedCategoryProvider.notifier).state = cat;
                              onSeeCategories();
                            },
                            backgroundColor: Colors.white,
                            side: const BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
                child: SectionHeader(title: 'Featured Products', action: 'See all', onAction: onSeeCategories),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 270,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: featured.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (context, i) => SizedBox(width: 170, child: ProductCard(product: featured[i])),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
                child: SectionHeader(title: 'Popular Right Now', action: 'Browse', onAction: onSeeCategories),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, i) => ProductCard(product: popular[i]),
                  childCount: popular.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, mainAxisSpacing: 14, crossAxisSpacing: 14, childAspectRatio: 0.68,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  const _SearchBar({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: 'Search products...',
        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.muted),
        suffixIcon: value.isNotEmpty
            ? IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => onChanged(''))
            : const Icon(Icons.tune_rounded, color: AppColors.muted),
      ),
    );
  }
}

class _PromoBanner extends StatelessWidget {
  final VoidCallback onTap;
  const _PromoBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 170,
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppColors.navy, Color(0xFF274060)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10, top: -10, bottom: -10,
            child: ClipRRect(
              borderRadius: const BorderRadius.horizontal(right: Radius.circular(24)),
              child: CachedNetworkImage(
                imageUrl: 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=600',
                width: 170, fit: BoxFit.cover,
                color: Colors.black.withValues(alpha: 0.15), colorBlendMode: BlendMode.darken,
                errorWidget: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(colors: [AppColors.navy.withValues(alpha: 0.95), AppColors.navy.withValues(alpha: 0.2)], begin: Alignment.centerLeft, end: Alignment.centerRight),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: AppColors.orange, borderRadius: BorderRadius.circular(20)),
                  child: const Text('NEW ARRIVALS', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.8)),
                ),
                const SizedBox(height: 10),
                const Text('Upgrade your\nlifestyle', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, height: 1.2)),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: onTap,
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10), minimumSize: Size.zero),
                  child: const Text('Shop Now'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptySearch extends StatelessWidget {
  const _EmptySearch();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded, size: 72, color: AppColors.muted.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            const Text('No products found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.navy)),
            const SizedBox(height: 8),
            const Text('Try a different keyword or browse categories.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted)),
          ],
        ),
      ),
    );
  }
}
