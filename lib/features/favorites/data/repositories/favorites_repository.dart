import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:createhub/features/discovery/data/discovery_models.dart';

class FavoritesRepository {
  final FirebaseFirestore firestore;
  final String userId;

  FavoritesRepository({
    required this.firestore,
    required this.userId,
  });

  // Get favorites for the current user.
  CollectionReference<Map<String, dynamic>> get favoritesCollection =>
      firestore.collection('users').doc(userId).collection('favorites');

  // // Get favorite products and artworks.
  // Future<List<Product>> getFavorites() async {
  //   final snapshot = await favoritesCollection.get();

  //   List<Product> products = [];

  //   for (var doc in snapshot.docs) {
  //     if (doc.id.startsWith('artwork:')) {
  //       // Get artwork ID.
  //       final artworkId = doc.id.substring('artwork:'.length);

  //       final artworkDoc = await firestore
  //           .collection('artworks')
  //           .doc(artworkId)
  //           .get();

  //       if (artworkDoc.exists) {
  //         final artwork = Artwork.fromMap(
  //           artworkDoc.id,
  //           artworkDoc.data()!,
  //         );

  //         if (artwork.isActive) {
  //           // Convert artwork for display in the favorites screen.
  //           products.add(
  //             Product(
  //               id: doc.id,
  //               name: artwork.title,
  //               description: artwork.description,
  //               price: artwork.price,
  //               sellerId: artwork.artistId,
  //               sellerName: artwork.artistName,
  //               categoryId: 'artworks',
  //               imageUrls: [
  //                 if (artwork.imageUrl != null)
  //                   artwork.imageUrl!,
  //               ],
  //             ),
  //           );
  //         }
  //       }
  //     } else {
  //       // Get regular product.
  //       final productDoc = await firestore
  //           .collection('products')
  //           .doc(doc.id)
  //           .get();

  //       if (productDoc.exists) {
  //         final product = Product.fromMap(
  //           productDoc.id,
  //           productDoc.data()!,
  //         );

  //         if (product.isVisible) {
  //           products.add(product);
  //         }
  //       }
  //     }
  //   }

  //   return products;
  // }
  Future<List<Product>> getFavorites() async {
    final snapshot = await favoritesCollection.get();
    final results = await Future.wait(
      snapshot.docs.map((doc) => _loadFavorite(doc.id)),
    );
    return results.whereType<Product>().toList();
  }

  Future<Product?> _loadFavorite(String id) async {
    if (id.startsWith('artwork:')) {
      final artworkId = id.substring('artwork:'.length);
      final artworkDoc = await firestore
          .collection('artworks')
          .doc(artworkId)
          .get();
      if (!artworkDoc.exists) return null;

      final artwork = Artwork.fromMap(artworkDoc.id, artworkDoc.data()!);
      if (!artwork.isActive) return null;

      return Product(
        id: id,
        name: artwork.title,
        description: artwork.description,
        price: artwork.price,
        sellerId: artwork.artistId,
        sellerName: artwork.artistName,
        categoryId: 'artworks',
        stock: 1,
        imageUrls: [if (artwork.imageUrl != null) artwork.imageUrl!],
      );
    }

    final productDoc = await firestore.collection('products').doc(id).get();
    if (!productDoc.exists) return null;

    final product = Product.fromMap(productDoc.id, productDoc.data()!);
    return product.isVisible ? product : null;
  }
  
  // Add a product or artwork to favorites.
  Future<void> addFavorite(String productId) async {
    if (productId.startsWith('artwork:')) {
      await favoritesCollection.doc(productId).set({
        'artworkId': productId.substring('artwork:'.length),
        'type': 'artwork',
      });
    } else {
      await favoritesCollection.doc(productId).set({
        'productId': productId,
      });
    }
  }

  // Remove a product or artwork from favorites.
  Future<void> removeFavorite(String productId) async {
    await favoritesCollection.doc(productId).delete();
  }
}