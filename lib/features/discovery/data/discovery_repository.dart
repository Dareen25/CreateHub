import 'discovery_models.dart';

/// Read access to the catalog shown to customers.
abstract class DiscoveryRepository {
  Future<List<Category>> getCategories();
  Future<List<Product>> getProducts();
  Future<List<Artwork>> getArtworks();
}

/// Thrown by repositories; [code] is a Firestore error code or `unknown`.
class DiscoveryException implements Exception {
  const DiscoveryException(this.code);

  final String code;

  bool get isPermissionDenied => code == 'permission-denied';

  @override
  String toString() => 'DiscoveryException($code)';
}
