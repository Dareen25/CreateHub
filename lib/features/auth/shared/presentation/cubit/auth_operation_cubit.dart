import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/auth_user.dart';
import '../../../domain/failures/auth_failure.dart';
import 'auth_operation_state.dart';

abstract class AuthOperationCubit extends Cubit<AuthOperationState> {
  AuthOperationCubit() : super(const AuthOperationState());

  Future<void> run(Future<AuthUser?> Function() operation) async {
    emit(const AuthOperationState(status: AuthStatus.loading));
    try {
      final user = await operation();
      emit(AuthOperationState(status: AuthStatus.success, user: user));
    } on AuthFailure catch (error) {
      emit(
        AuthOperationState(status: AuthStatus.failure, errorCode: error.code),
      );
    } catch (_) {
      emit(
        const AuthOperationState(
          status: AuthStatus.failure,
          errorCode: 'unknown',
        ),
      );
    }
  }
}
