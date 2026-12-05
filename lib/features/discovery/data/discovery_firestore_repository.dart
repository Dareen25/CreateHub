import 'package:cloud_firestore/cloud_firestore.dart';
import 'discovery_models.dart';
import 'discovery_repository.dart';

/// Collections: categories, products, artworks (see FIRESTORE_SCHEMA.md).
class FirestoreDiscoveryRepository implements DiscoveryRepository {
  FirestoreDiscoveryRepository([FirebaseFirestore? db]) : _dbOverride = db;
  final FirebaseFirestore? _dbOverride;
  // Read lazily so a missing Firebase.initializeApp() becomes a normal error, not a crash.
  FirebaseFirestore get _db => _dbOverride ?? FirebaseFirestore.instance;

  @override
  Future<List<ProductCategory>> categories() async {
    final s = await _db.collection('categories').get();
    return ProductCategory.parseAll(s.docs.map((d) => MapEntry(d.id, d.data())));
  }

  /// Only approved + active products reach customers.
  @override
  Future<List<Product>> products(List<ProductCategory> categories) async {
    final s = await _db
        .collection('products')
        .where('approvalStatus', isEqualTo: ProductStatus.published)
        .where('isActive', isEqualTo: true)
        .get();
    return Product.parseAll(s.docs.map((d) => MapEntry(d.id, d.data())), categories).where((p) => p.visible).toList();
  }

  /// Firestore has no "contains" search, so the match is done on the device.
  @override
  Future<List<Product>> searchProducts(String query, List<ProductCategory> categories, {Section? section}) async {
    final all = await products(categories);
    return all.where((p) => productMatches(p, query, section)).toList();
  }

  @override
  Future<List<Artwork>> artworks() async {
    final s = await _db.collection('artworks').get();
    return s.docs.map((d) => Artwork.fromMap(d.id, d.data())).where((a) => a.isActive).toList();
  }
}
