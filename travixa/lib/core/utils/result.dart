/// A lightweight, dependency-free "Either"-style result type.
///
/// Use cases and repositories return `Result<T>` instead of throwing, so
/// the presentation layer can pattern-match success/failure without
/// wrapping every call in try/catch.
sealed class Result<T> {
  const Result();

  const factory Result.success(T data) = Success<T>;
  const factory Result.failure(Failure failure) = ResultFailure<T>;

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is ResultFailure<T>;

  R when<R>({
    required R Function(T data) success,
    required R Function(Failure failure) failure,
  }) {
    final self = this;
    if (self is Success<T>) return success(self.data);
    if (self is ResultFailure<T>) return failure(self.failure);
    throw StateError('Unreachable');
  }
}

final class Success<T> extends Result<T> {
  const Success(this.data);
  final T data;
}

final class ResultFailure<T> extends Result<T> {
  const ResultFailure(this.failure);
  final Failure failure;
}

/// Domain-level failure — deliberately simpler than [NetworkExceptions],
/// which lives in the network layer. Data sources translate network/cache
/// exceptions into a [Failure] before returning from the repository.
class Failure {
  const Failure(this.message, {this.code});
  final String message;
  final String? code;

  @override
  String toString() => message;
}
