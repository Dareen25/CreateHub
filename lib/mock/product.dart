enum ProductCategory { artSupplies, artworks, diyMakers, handmade }
class Product{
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
}