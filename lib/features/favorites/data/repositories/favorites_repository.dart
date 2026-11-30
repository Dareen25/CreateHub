
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:createhub/mock/product.dart';

// TO DO
// Use the shared ProductModel when it is ready.
// Confirm the collection names with the team.

class FavoritesRepository {
  final FirebaseFirestore firestore;
  final String userId;

  FavoritesRepository({
    required this.firestore,
    required this.userId,
  });


  CollectionReference<Map<String, dynamic>> get favoritesCollection =>
      firestore
          .collection('users')
          .doc(userId)
          .collection('favorites');

 
  Future<List<Product>> getFavorites() async {
    final snapshot = await favoritesCollection.get();

    List<Product> products = [];

    for (var doc in snapshot.docs) {
      final productDoc = await firestore
          .collection('products')
          .doc(doc.id)
          .get();

      if (productDoc.exists) {
        products.add(
          Product.fromFirestore(
            productDoc.id,
            productDoc.data()!,
          ),
        );
      }
    }

    return products;
  }


  Future<void> addFavorite(Product product) async {
    await favoritesCollection.doc(product.id).set({
      'productId': product.id,
    });
  }

  
  Future<void> removeFavorite(Product product) async {
    await favoritesCollection.doc(product.id).delete();
  }
}
