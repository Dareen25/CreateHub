import '../../../shared/presentation/cubit/auth_operation_cubit.dart';
import '../../domain/usecases/register_account.dart';

class RegisterCubit extends AuthOperationCubit {
  RegisterCubit(this._register);

  final RegisterAccount _register;

  Future<void> register(String email, String password) =>
      run(() => _register(email: email.trim(), password: password));
}
