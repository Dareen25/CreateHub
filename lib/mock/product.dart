
enum ProductCategory {
  artSupplies,
  artworks,
  diyMakers,
  handmade
}

class Product {
  final String id;
  final String name;
  final String sellerName;
  final double price;
  final ProductCategory category;
  final double rating;
  final int stock;
  final String? imageUrl;

  const Product({
    required this.id,
    required this.name,
    required this.sellerName,
    required this.price,
    required this.category,
    this.rating = 0,
    this.stock = 10,
    this.imageUrl,
  });

  bool get inStock => stock > 0;

  // Convert Firestore data to a Product object.
  factory Product.fromFirestore(
    String id,
    Map<String, dynamic> data,
  ) {
    return Product(
      id: id,
      name: data['name'],
      sellerName: data['sellerName'],
      price: (data['price'] as num).toDouble(),
      category: ProductCategory.values.byName(data['category']),
      rating: (data['rating'] as num? ?? 0).toDouble(),
      stock: (data['stock'] as num? ?? 0).toInt(),
      imageUrl: data['imageUrl'],
    );
  }
}
