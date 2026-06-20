import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../shared/models/user_model.dart';

enum AuthStatus { unknown, authenticating, authenticated, unauthenticated }

/// Immutable state for the authentication flow.
class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.failure,
    this.isSubmitting = false,
  });

  final AuthStatus status;
  final UserModel? user;
  final Failure? failure;
  final bool isSubmitting;

  bool get isAuthenticated => status == AuthStatus.authenticated && user != null;

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    Failure? failure,
    bool? isSubmitting,
    bool clearFailure = false,
    bool clearUser = false,
  }) =>
      AuthState(
        status: status ?? this.status,
        user: clearUser ? null : (user ?? this.user),
        failure: clearFailure ? null : (failure ?? this.failure),
        isSubmitting: isSubmitting ?? this.isSubmitting,
      );

  @override
  List<Object?> get props => <Object?>[status, user, failure, isSubmitting];
}
