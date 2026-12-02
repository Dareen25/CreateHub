import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/auth_user.dart';
import '../../domain/failures/auth_failure.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../register/domain/entities/registration_profile.dart';
import '../datasources/firebase_auth_data_source.dart';
import '../datasources/firebase_user_profile_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._dataSource, this._profileDataSource);
  final FirebaseAuthDataSource _dataSource;
  final FirebaseUserProfileDataSource _profileDataSource;

  AuthUser _toEntity(User? user) {
    if (user == null) throw const AuthFailure('unknown');
    return AuthUser(
      id: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
    );
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      return _toEntity(
        (await _dataSource.signIn(email: email, password: password)).user,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(error.code);
    } on FirebaseException catch (error) {
      throw AuthFailure(
        error.code == 'no-app' ? 'firebase-not-configured' : error.code,
      );
    }
  }

  @override
  Future<AuthUser> register({
    required String email,
    required String password,
    required RegistrationProfile profile,
  }) async {
    try {
      final user = (await _dataSource.register(
        email: email,
        password: password,
      )).user;
      if (user == null) throw const AuthFailure('unknown');

      try {
        await _dataSource.updateDisplayName(displayName: profile.fullName);
        await _profileDataSource.createProfile(
          uid: user.uid,
          email: email,
          profile: profile,
        );
      } on FirebaseException {
        // Avoid leaving an Auth account without its required Firestore profile.
        try {
          await _dataSource.deleteCurrentUser();
        } on FirebaseException {
          // Keep the original profile-write failure as the useful error.
        }
        throw const AuthFailure('profile-save-failed');
      }

      return _toEntity(user);
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(error.code);
    } on FirebaseException catch (error) {
      throw AuthFailure(
        error.code == 'no-app' ? 'firebase-not-configured' : error.code,
      );
    }
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _dataSource.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(error.code);
    } on FirebaseException catch (error) {
      throw AuthFailure(
        error.code == 'no-app' ? 'firebase-not-configured' : error.code,
      );
    }
  }
}
