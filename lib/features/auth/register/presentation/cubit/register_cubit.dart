import '../../../shared/presentation/cubit/auth_operation_cubit.dart';
import '../../domain/usecases/register_account.dart';
import '../../domain/entities/registration_profile.dart';

class RegisterCubit extends AuthOperationCubit {
  RegisterCubit(this._register);

  final RegisterAccount _register;

  Future<void> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
    String? shopName,
    String? phoneNumber,
    String? bio,
  }) => run(
    () => _register(
      email: email.trim(),
      password: password,
      profile: RegistrationProfile(
        fullName: fullName.trim(),
        role: role,
        shopName: shopName?.trim(),
        phoneNumber: phoneNumber?.trim(),
        bio: bio?.trim(),
      ),
    ),
  );
}
