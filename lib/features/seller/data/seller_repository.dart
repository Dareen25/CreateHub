import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../discovery/data/discovery_models.dart';

/// Inline image: stored inside the Firestore document as a data URI.
String inlineImageData(Uint8List bytes, String name) {
  final mime = name.toLowerCase().endsWith('.png') ? 'image/png' : 'image/jpeg';
  return 'data:$mime;base64,${base64Encode(bytes)}';
}

class PickedImage {
  const PickedImage(this.bytes, this.name);
  final Uint8List bytes;
  final String name;
}

abstract class SellerRepository {
  Future<List<ProductCategory>> categories();
  Future<List<Product>> myProducts(String sellerId, List<ProductCategory> categories);
  Future<List<Artwork>> myArtworks(String sellerId);

  /// Creates when id is empty, otherwise updates. Returns the saved item (with id).
  Future<Product> saveProduct(Product p);
  Future<Artwork> saveArtwork(Artwork a);
  Future<void> deleteProduct(String id);
  Future<void> deleteArtwork(String id);

  /// Returns the image as a string that is saved in the document.
  Future<String> uploadImage(String folder, Uint8List bytes, String name);
}

class FirestoreSellerRepository implements SellerRepository {
  FirestoreSellerRepository({FirebaseFirestore? db}) : _dbOverride = db;
  final FirebaseFirestore? _dbOverride;
  FirebaseFirestore get _db => _dbOverride ?? FirebaseFirestore.instance;

  @override
  Future<List<ProductCategory>> categories() async {
    final s = await _db.collection('categories').get();
    return ProductCategory.parseAll(s.docs.map((d) => MapEntry(d.id, d.data())));
  }

  @override
  Future<List<Product>> myProducts(String sellerId, List<ProductCategory> categories) async {
    final s = await _db.collection('products').where('sellerId', isEqualTo: sellerId).get();
    return Product.parseAll(s.docs.map((d) => MapEntry(d.id, d.data())), categories);
  }

  @override
  Future<List<Artwork>> myArtworks(String sellerId) async {
    final s = await _db.collection('artworks').where('artistId', isEqualTo: sellerId).get();
    return s.docs.map((d) => Artwork.fromMap(d.id, d.data())).toList();
  }

  @override
  Future<Product> saveProduct(Product p) async {
    final col = _db.collection('products');
    if (p.id.isEmpty) {
      final ref = col.doc();
      final saved = p.copyWith(id: ref.id);
      await ref.set({...saved.toMap(), 'createdAt': FieldValue.serverTimestamp(), 'updatedAt': FieldValue.serverTimestamp()});
      return saved;
    }
    // Update only what a seller may change (never rating fields).
    await col.doc(p.id).update({
      'sellerName': p.sellerName,
      'categoryId': p.categoryId,
      'section': p.section.name,
      'name': {'en': p.nameEn, 'ar': p.nameAr},
      'description': p.description,
      'price': p.price,
      'stock': p.stock,
      'discountPercent': p.discountPercent,
      'approvalStatus': p.approvalStatus,
      'isActive': p.isActive,
      'imageUrl': p.imageUrls,
      if (p.approvalStatus != ProductStatus.rejected) 'rejectionReason': FieldValue.delete(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return p;
  }

  @override
  Future<Artwork> saveArtwork(Artwork a) async {
    final col = _db.collection('artworks');
    final ref = a.id.isEmpty ? col.doc() : col.doc(a.id);
    final saved = a.copyWith(id: ref.id);
    await ref.set({...saved.toMap(), 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
    return saved;
  }

  @override
  Future<void> deleteProduct(String id) => _db.collection('products').doc(id).delete();
  @override
  Future<void> deleteArtwork(String id) => _db.collection('artworks').doc(id).delete();

  @override
  Future<String> uploadImage(String folder, Uint8List bytes, String name) async => inlineImageData(bytes, name);
}
