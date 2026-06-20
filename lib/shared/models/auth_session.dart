import 'package:equatable/equatable.dart';

import 'auth_token.dart';
import 'user_model.dart';

/// The result of a successful authentication: the token pair plus the user.
class AuthSession extends Equatable {
  const AuthSession({required this.token, required this.user});

  final AuthToken token;
  final UserModel user;

  @override
  List<Object?> get props => <Object?>[token, user];
}
