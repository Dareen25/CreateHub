import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:createhub/features/discovery/data/discovery_models.dart';

// This repository handles favorites in Firestore.
//steps:
// 1. Get the favorites collection for the current user.
// 2. Get favorite products from Firestore.
// 3. Add a product to favorites using its ID.
// 4. Remove a product from favorites using its ID.

class FavoritesRepository {
  final FirebaseFirestore firestore;
  final String userId;

  FavoritesRepository({required this.firestore, required this.userId});

  // Get the favorites collection for the current user.
  CollectionReference<Map<String, dynamic>> get favoritesCollection =>
      firestore.collection('users').doc(userId).collection('favorites');

  // Get favorite products from Firestore
  //get snapshot from database
  //get document for each snapshot
  //check if document exists
  //if exists, create product from document data
  //check if product is visible
  //if visible, add product to list
  Future<List<Product>> getFavorites() async {
    final snapshot = await favoritesCollection.get();
    List<Product> products = [];
    for (var doc in snapshot.docs) {
      final productDoc = await firestore
          .collection('products')
          .doc(doc.id)
          .get();

      if (productDoc.exists) {
        final product = Product.fromMap(productDoc.id, productDoc.data()!);

        if (product.isVisible) {
          products.add(product);
        }
      }
    }

    return products;
  }

  // Add a product to favorites using its ID.
  Future<void> addFavorite(String productId) async {
    await favoritesCollection.doc(productId).set({'productId': productId});
  }

  // Remove a product from favorites using its ID.
  Future<void> removeFavorite(String productId) async {
    await favoritesCollection.doc(productId).delete();
  }
}
