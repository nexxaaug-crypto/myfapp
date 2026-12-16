class Product {
  final String id;
  final String name;
  final String description;
  final int price; // RWF
  final String imageUrl;
  final String category;
  final bool featured;
  final bool popular;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.category,
    this.featured = false,
    this.popular = false,
  });

  factory Product.fromMap(Map<String, dynamic> m) => Product(
        id: m['id'].toString(),
        name: m['name'] as String,
        description: (m['description'] ?? '') as String,
        price: (m['price'] is num) ? (m['price'] as num).round() : int.parse(m['price'].toString()),
        imageUrl: m['image_url'] as String,
        category: m['category'] as String,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'price': price,
        'image_url': imageUrl,
        'category': category,
      };
}
