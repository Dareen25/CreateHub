import '../entities/auth_user.dart';
import '../../register/domain/entities/registration_profile.dart';

abstract interface class AuthRepository {
  Future<AuthUser> signIn({required String email, required String password});
  Future<AuthUser> register({
    required String email,
    required String password,
    required RegistrationProfile profile,
  });
  Future<void> sendPasswordResetEmail({required String email});
}
