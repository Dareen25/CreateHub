import '../../../shared/presentation/cubit/auth_operation_cubit.dart';
import '../../domain/usecases/send_password_reset.dart';

class ForgetPasswordCubit extends AuthOperationCubit {
  ForgetPasswordCubit(this._sendPasswordReset);

  final SendPasswordReset _sendPasswordReset;

  Future<void> sendPasswordReset(String email) => run(() async {
    await _sendPasswordReset(email: email.trim());
    return null;
  });
}
