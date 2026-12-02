import '../../../domain/entities/auth_user.dart';
import '../../../domain/repositories/auth_repository.dart';
import '../entities/registration_profile.dart';

class RegisterAccount {
  const RegisterAccount(this._repository);
  final AuthRepository _repository;

  Future<AuthUser> call({
    required String email,
    required String password,
    required RegistrationProfile profile,
  }) =>
      _repository.register(email: email, password: password, profile: profile);
}
