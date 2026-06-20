import '../error/failures.dart';

/// A lightweight functional `Result` type (an `Either`-style union) used as the
/// return type of every repository method.
///
/// This keeps error handling explicit and avoids leaking exceptions into the
/// presentation layer.
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Error<T>;

  /// Returns the value if successful, otherwise null.
  T? get valueOrNull => this is Success<T> ? (this as Success<T>).value : null;

  /// Returns the failure if this is an error, otherwise null.
  Failure? get failureOrNull =>
      this is Error<T> ? (this as Error<T>).failure : null;

  /// Pattern-matches over the two cases.
  R when<R>({
    required R Function(T value) success,
    required R Function(Failure failure) failure,
  }) {
    final Result<T> self = this;
    if (self is Success<T>) return success(self.value);
    return failure((self as Error<T>).failure);
  }
}

class Success<T> extends Result<T> {
  const Success(this.value);
  final T value;
}

class Error<T> extends Result<T> {
  const Error(this.failure);
  final Failure failure;
}
