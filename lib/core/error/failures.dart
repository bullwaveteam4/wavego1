import 'package:equatable/equatable.dart';

/// User-facing, transport-agnostic error type returned by repositories.
sealed class Failure extends Equatable {
  const Failure(this.message, {this.code});
  final String message;
  final String? code;

  @override
  List<Object?> get props => <Object?>[message, code];
}

class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.code});
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection. Please try again.']);
}

class TimeoutFailure extends Failure {
  const TimeoutFailure([super.message = 'The request timed out. Please retry.']);
}

class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Authentication failed.', String? code])
      : super(code: code);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Could not read local data.']);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Something went wrong.']);
}

/// Coerces any thrown [Object] into a [Failure] for the UI layer.
///
/// Async providers in this app throw [Failure] instances directly, so this is
/// usually a passthrough; anything else is wrapped as an [UnknownFailure].
Failure asFailure(Object? error) {
  if (error is Failure) return error;
  return UnknownFailure(error?.toString() ?? 'Something went wrong.');
}
