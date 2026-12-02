import 'package:cloud_firestore/cloud_firestore.dart';

import '../../register/domain/entities/registration_profile.dart';

abstract interface class FirebaseUserProfileDataSource {
  Future<void> createProfile({
    required String uid,
    required String email,
    required RegistrationProfile profile,
  });
}

class FirebaseUserProfileDataSourceImpl
    implements FirebaseUserProfileDataSource {
  FirebaseUserProfileDataSourceImpl(this._firestoreFactory);

  final FirebaseFirestore Function() _firestoreFactory;

  @override
  Future<void> createProfile({
    required String uid,
    required String email,
    required RegistrationProfile profile,
  }) async {
    final data = <String, Object?>{
      'uid': uid,
      'email': email,
      'fullName': profile.fullName,
      'role': profile.role,
      'createdAt': FieldValue.serverTimestamp(),
    };

    if (profile.isArtistSeller) {
      data.addAll({
        'shopName': profile.shopName,
        'phoneNumber': profile.phoneNumber,
        'bio': profile.bio,
      });
    }

    await _firestoreFactory().collection('users').doc(uid).set(data);
  }
}
