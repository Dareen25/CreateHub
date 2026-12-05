import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// ONE place to match the team's Firestore user document (users/{uid}).
/// Open Firebase Console > Firestore > users > (a seller doc) and fix these if different.
class SellerConfig {
  static const usersCollection = 'users';
  static const roleField = 'role'; // e.g. role: "seller"
  static const sellerValue = 'seller'; // compared in lower case
  static const adminValue = 'admin';
  static const nameField = 'fullName'; // display name stored in the user doc

  /// Photos are compressed and saved inside the Firestore document (Cloud Storage needs the paid Blaze plan).
  static const maxImageBytes = 135 * 1024; // per image, keeps each document under Firestore's 1 MB limit
  static const maxProductImages = 4;
  static const maxArtworkImages = 3;
}

class SellerIdentity extends Equatable {
  const SellerIdentity(this.uid, this.name);
  final String uid, name;
  @override
  List<Object?> get props => [uid, name];
}

abstract class SellerSession {
  /// Returns null when nobody is signed in or the user is not a seller.
  Future<SellerIdentity?> currentSeller();
}

class FirebaseSellerSession implements SellerSession {
  FirebaseSellerSession({FirebaseAuth? auth, FirebaseFirestore? db})
      : _authOverride = auth,
        _dbOverride = db;
  final FirebaseAuth? _authOverride;
  final FirebaseFirestore? _dbOverride;
  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;
  FirebaseFirestore get _db => _dbOverride ?? FirebaseFirestore.instance;

  @override
  Future<SellerIdentity?> currentSeller() async {
    final u = _auth.currentUser;
    if (u == null) return null;
    final doc = await _db.collection(SellerConfig.usersCollection).doc(u.uid).get();
    final data = doc.data();
    if (data == null) return null;
    final role = (data[SellerConfig.roleField] ?? '').toString().toLowerCase().trim();
    if (role != SellerConfig.sellerValue) return null;
    final name = (data[SellerConfig.nameField] ?? u.displayName ?? u.email ?? 'Seller').toString();
    return SellerIdentity(u.uid, name);
  }
}
