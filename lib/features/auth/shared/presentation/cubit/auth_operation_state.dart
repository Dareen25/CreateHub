import 'package:equatable/equatable.dart';

import '../../../domain/entities/auth_user.dart';

enum AuthStatus { initial, loading, success, failure }

class AuthOperationState extends Equatable {
  const AuthOperationState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorCode,
  });

  final AuthStatus status;
  final AuthUser? user;
  final String? errorCode;

  @override
  List<Object?> get props => [status, user, errorCode];
}
