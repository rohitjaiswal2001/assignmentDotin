import '../error/failure.dart';

/// Tiny Either-ish type. dartz felt like overkill for two use cases so this is
/// hand rolled - it only needs to carry a value or a [Failure].
sealed class Result<T> {
  const Result();

  const factory Result.ok(T value) = Ok<T>;
  const factory Result.err(Failure failure) = Err<T>;

  bool get isOk => this is Ok<T>;

  R fold<R>(R Function(Failure failure) onError, R Function(T value) onData) {
    return switch (this) {
      Ok<T>(:final value) => onData(value),
      Err<T>(:final failure) => onError(failure),
    };
  }
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}
