import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/auth_user.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/watch_auth_state.dart';

class SessionState extends Equatable {
  const SessionState({this.user, this.isLoading = true});
  final AuthUser? user;
  final bool isLoading;

  bool get isSignedIn => user != null;

  @override
  List<Object?> get props => [user, isLoading];
}

/// App-wide signed-in/signed-out state. Register as a singleton and provide it
/// above MaterialApp so every tab sees the same session.
class SessionCubit extends Cubit<SessionState> {
  SessionCubit(this._watchAuthState, this._signOut)
    : super(const SessionState()) {
    _listen();
  }

  final WatchAuthState _watchAuthState;
  final SignOut _signOut;
  StreamSubscription<AuthUser?>? _sub;

  void _listen() {
    try {
      _sub = _watchAuthState().listen(
        (user) => emit(SessionState(user: user, isLoading: false)),
        onError: (_) => emit(const SessionState(isLoading: false)),
      );
    } catch (_) {
      // Firebase not configured yet -> behave as signed out.
      emit(const SessionState(isLoading: false));
    }
  }

  Future<void> signOut() => _signOut();

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
