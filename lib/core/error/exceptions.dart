/// Low-level exceptions thrown by data sources and the network layer.
///
/// These are caught in repositories and converted into [Failure]s so the
/// presentation layer never depends on transport details.
library;

class AppException implements Exception {
  const AppException(this.message, {this.code});
  final String message;
  final String? code;

  @override
  String toString() => 'AppException($code): $message';
}

class ServerException extends AppException {
  const ServerException(super.message, {super.code});
}

class NetworkException extends AppException {
  const NetworkException([super.message = 'No internet connection']);
}

class TimeoutException extends AppException {
  const TimeoutException([super.message = 'The request timed out']);
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Session expired']);
}

class CacheException extends AppException {
  const CacheException([super.message = 'Cache error']);
}

class ValidationException extends AppException {
  const ValidationException(super.message);
}
