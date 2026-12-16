import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myshop/core/constants/catalog_data.dart';
import 'package:myshop/core/constants/formatters.dart';
import 'package:myshop/models/cart_item.dart';

void main() {
  test('catalog contains 20 products with the exact image URLs', () {
    expect(CatalogData.products.length, 20);
    const expected = [
      'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=600',
      'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=600',
      'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=600',
      'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?w=600',
      'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=600',
      'https://images.unsplash.com/photo-1511499767150-a48a237f0083?w=600',
      'https://images.unsplash.com/photo-1529139574466-a303027c1d8b?w=600',
      'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=600',
      'https://images.unsplash.com/photo-1584917865442-de89df76afd3?w=600',
      'https://images.unsplash.com/photo-1602143407151-7111542de6e8?w=600',
      'https://images.unsplash.com/photo-1571781926291-c477ebfd024b?w=600',
      'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=600',
      'https://images.unsplash.com/photo-1503602642458-232111445657?w=600',
      'https://images.unsplash.com/photo-1493663284031-b7e3aefcae8e?w=600',
      'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?w=600',
      'https://images.unsplash.com/photo-1544244015-0df4b3ffc6b0?w=600',
      'https://images.unsplash.com/photo-1608043152269-423dbba4e7e1?w=600',
      'https://images.unsplash.com/photo-1541643600914-78b084683601?w=600',
      'https://images.unsplash.com/photo-1552346154-21d32810aba3?w=600',
      'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?w=600',
    ];
    expect(CatalogData.products.map((p) => p.imageUrl).toList(), expected);
  });

  test('search filters by name case-insensitively', () {
    final results = CatalogData.search('sneakers');
    expect(results.length, 1);
    expect(results.first.name, 'AirStride Sneakers');
    expect(CatalogData.search('HEADPHONES').length, 1);
    expect(CatalogData.search('zzzz').isEmpty, true);
  });

  test('category filter works', () {
    expect(CatalogData.byCategory('All').length, 20);
    expect(CatalogData.byCategory('Electronics').length, 6);
    expect(CatalogData.byCategory('Fashion').length, 4);
    expect(CatalogData.byCategory('Home & Living').length, 5);
    expect(CatalogData.byCategory('Beauty').length, 2);
    expect(CatalogData.byCategory('Accessories').length, 3);
  });

  test('cart line total and formatting', () {
    final p = CatalogData.products.first;
    final item = CartItem(product: p, quantity: 2);
    expect(item.lineTotal, p.price * 2);
    expect(Formatters.rwf(45000), 'RWF 45,000');
  });
}
