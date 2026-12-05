import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../discovery/data/discovery_models.dart';
import '../../seller/data/seller_config.dart';

class AdminIdentity {
  const AdminIdentity(this.uid, this.name);
  final String uid, name;
}

abstract class ProductReviewRepository {
  /// null when nobody is signed in or the user is not an admin.
  Future<AdminIdentity?> currentAdmin();
  Future<List<ProductCategory>> categories();
  Future<List<Product>> pendingProducts(List<ProductCategory> categories);
  Future<void> review(Product p, {required bool approve, required String adminUid, String reason = ''});
}

class FirestoreProductReviewRepository implements ProductReviewRepository {
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  FirebaseAuth get _auth => FirebaseAuth.instance;

  @override
  Future<AdminIdentity?> currentAdmin() async {
    final u = _auth.currentUser;
    if (u == null) return null;
    final data = (await _db.collection(SellerConfig.usersCollection).doc(u.uid).get()).data();
    if (data == null) return null;
    final role = (data[SellerConfig.roleField] ?? '').toString().toLowerCase().trim();
    if (role != SellerConfig.adminValue) return null;
    return AdminIdentity(u.uid, (data[SellerConfig.nameField] ?? u.displayName ?? u.email ?? 'Admin').toString());
  }

  @override
  Future<List<ProductCategory>> categories() async {
    final s = await _db.collection('categories').get();
    return ProductCategory.parseAll(s.docs.map((d) => MapEntry(d.id, d.data())));
  }

  @override
  Future<List<Product>> pendingProducts(List<ProductCategory> categories) async {
    final s = await _db.collection('products').where('approvalStatus', isEqualTo: ProductStatus.pending).get();
    return Product.parseAll(s.docs.map((d) => MapEntry(d.id, d.data())), categories);
  }

  @override
  Future<void> review(Product p, {required bool approve, required String adminUid, String reason = ''}) {
    return _db.collection('products').doc(p.id).update({
      'approvalStatus': approve ? ProductStatus.published : ProductStatus.rejected,
      'rejectionReason': approve || reason.isEmpty ? FieldValue.delete() : reason,
      'reviewedBy': adminUid,
      'reviewedAt': FieldValue.serverTimestamp(),
    });
  }
}
