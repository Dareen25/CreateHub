import 'package:cloud_firestore/cloud_firestore.dart';

import 'discovery_models.dart';
import 'discovery_repository.dart';

/// Reads `categories`, `products` and `artworks` from Cloud Firestore.
///
/// The catalog is small, so each collection is fetched once and filtered on
/// the device. That keeps search working for Arabic and avoids composite
/// indexes. Switch to paged queries if the catalog grows into the thousands.
class DiscoveryFirestoreRepository implements DiscoveryRepository {
  // Lazy so the app still opens when Firebase is not configured yet.
  DiscoveryFirestoreRepository(this._firestore);

  final FirebaseFirestore Function() _firestore;

  @override
  Future<List<Category>> getCategories() async {
    final docs = await _read('categories');
    return docs
        .map((doc) => Category.fromMap(doc.id, doc.data()))
        .where((category) => category.isActive)
        .toList();
  }

  @override
  Future<List<Product>> getProducts() async {
    final docs = await _read('products');
    return docs
        .map((doc) => Product.fromMap(doc.id, doc.data()))
        .where((product) => product.isVisible)
        .toList();
  }

  @override
  Future<List<Artwork>> getArtworks() async {
    final docs = await _read('artworks');
    return docs
        .map((doc) => Artwork.fromMap(doc.id, doc.data()))
        .where((artwork) => artwork.isActive)
        .toList();
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _read(
    String collection,
  ) async {
    try {
      final snapshot = await _firestore().collection(collection).get();
      return snapshot.docs;
    } on FirebaseException catch (error) {
      throw DiscoveryException(error.code);
    } on Object {
      // Firebase.initializeApp never ran (no firebase_options yet).
      throw const DiscoveryException('unknown');
    }
  }
}
