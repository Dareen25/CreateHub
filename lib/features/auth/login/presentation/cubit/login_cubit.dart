import '../../../shared/presentation/cubit/auth_operation_cubit.dart';
import '../../domain/usecases/sign_in.dart';

class LoginCubit extends AuthOperationCubit {
  LoginCubit(this._signIn);

  final SignIn _signIn;

  Future<void> signIn(String email, String password) =>
      run(() => _signIn(email: email.trim(), password: password));
}
