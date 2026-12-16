import '../models/product.dart';

class CatalogData {
  static const _urls = <String>[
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

  static final List<Product> products = [
    Product(id: 'p1', name: 'AirStride Sneakers', description: 'Lightweight everyday sneakers with breathable mesh and cushioned sole for all-day comfort.', price: 45000, imageUrl: _urls[0], category: 'Fashion', featured: true, popular: true),
    Product(id: 'p2', name: 'Classic Timepiece', description: 'Minimal analog watch with a genuine leather strap, water resistance, and timeless style.', price: 65000, imageUrl: _urls[1], category: 'Accessories', featured: true, popular: true),
    Product(id: 'p3', name: 'Studio Headphones', description: 'Over-ear headphones delivering rich sound, deep bass, and all-day comfort.', price: 78000, imageUrl: _urls[2], category: 'Electronics', featured: true, popular: true),
    Product(id: 'p4', name: 'Retro Film Camera', description: 'Compact camera for capturing timeless moments with classic style and sharp detail.', price: 120000, imageUrl: _urls[3], category: 'Electronics', featured: true),
    Product(id: 'p5', name: 'Smartphone Pro', description: 'Sleek smartphone with a vibrant display, fast performance, and a pro-grade camera.', price: 280000, imageUrl: _urls[4], category: 'Electronics', featured: true, popular: true),
    Product(id: 'p6', name: 'Sunset Shades', description: 'UV-protective sunglasses with a modern classic frame that suits every look.', price: 25000, imageUrl: _urls[5], category: 'Accessories', popular: true),
    Product(id: 'p7', name: 'Urban Outfit Set', description: 'Effortless casual outfit curated for city life, blending comfort and style.', price: 55000, imageUrl: _urls[6], category: 'Fashion', popular: true),
    Product(id: 'p8', name: 'Travel Backpack', description: 'Durable backpack with a padded laptop sleeve and smart pockets for every journey.', price: 52000, imageUrl: _urls[7], category: 'Accessories', featured: true),
    Product(id: 'p9', name: 'Signature Handbag', description: 'Elegant handbag crafted for everyday sophistication with premium finishes.', price: 72000, imageUrl: _urls[8], category: 'Fashion'),
    Product(id: 'p10', name: 'Hydro Water Bottle', description: 'Insulated stainless bottle that keeps drinks cold for 24h or hot for 12h.', price: 18000, imageUrl: _urls[9], category: 'Home & Living', popular: true),
    Product(id: 'p11', name: 'Glow Serum', description: 'Nourishing face serum for a natural radiant glow, suitable for all skin types.', price: 32000, imageUrl: _urls[10], category: 'Beauty', featured: true),
    Product(id: 'p12', name: 'Lounge Sofa', description: 'Cozy modern sofa that elevates any living room with plush comfort.', price: 350000, imageUrl: _urls[11], category: 'Home & Living'),
    Product(id: 'p13', name: 'Wooden Stool', description: 'Handcrafted wooden stool with a minimalist design, perfect as accent seating.', price: 40000, imageUrl: _urls[12], category: 'Home & Living'),
    Product(id: 'p14', name: 'Accent Armchair', description: 'Comfortable accent chair with soft fabric finish and solid wood legs.', price: 180000, imageUrl: _urls[13], category: 'Home & Living'),
    Product(id: 'p15', name: 'Ultrabook Laptop', description: 'Powerful slim laptop for work and creativity on the go with all-day battery.', price: 950000, imageUrl: _urls[14], category: 'Electronics', featured: true),
    Product(id: 'p16', name: 'Tablet Plus', description: 'Versatile tablet perfect for entertainment, reading, and productivity.', price: 420000, imageUrl: _urls[15], category: 'Electronics'),
    Product(id: 'p17', name: 'Portable Speaker', description: 'Compact Bluetooth speaker with punchy sound and 12-hour playtime.', price: 38000, imageUrl: _urls[16], category: 'Electronics', popular: true),
    Product(id: 'p18', name: 'Essence Perfume', description: 'A refined fragrance with warm, lasting notes for a memorable impression.', price: 60000, imageUrl: _urls[17], category: 'Beauty', popular: true),
    Product(id: 'p19', name: 'Sport Trainers', description: 'Comfortable trainers built for daily movement with grippy rubber outsole.', price: 48000, imageUrl: _urls[18], category: 'Fashion'),
    Product(id: 'p20', name: 'Amber Desk Lamp', description: 'Warm ambient desk lamp for a cozy workspace with adjustable brightness.', price: 35000, imageUrl: _urls[19], category: 'Home & Living', popular: true),
  ];

  static List<Product> byCategory(String category) {
    if (category == 'All') return products;
    return products.where((p) => p.category == category).toList();
  }

  static List<Product> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return products;
    return products.where((p) => p.name.toLowerCase().contains(q) || p.category.toLowerCase().contains(q)).toList();
  }

  static Product? byId(String id) {
    try {
      return products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }
}
