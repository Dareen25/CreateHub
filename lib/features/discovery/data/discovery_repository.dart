import 'discovery_models.dart';

bool productMatches(Product p, String query, Section? section) {
  final q = query.toLowerCase();
  if (section != null && p.section != section) return false;
  return p.nameEn.toLowerCase().contains(q) ||
      p.nameAr.contains(query) ||
      p.sellerName.toLowerCase().contains(q) ||
      p.tags.any((t) => t.toLowerCase().contains(q));
}

abstract class DiscoveryRepository {
  Future<List<ProductCategory>> categories();
  Future<List<Product>> products(List<ProductCategory> categories);
  Future<List<Product>> searchProducts(String query, List<ProductCategory> categories, {Section? section});
  Future<List<Artwork>> artworks();
}
