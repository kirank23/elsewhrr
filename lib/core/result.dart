/// Why an operation failed. Messages are human, never raw exceptions.
enum FailureKind {
  offline,
  network,
  notFound,
  validation,
  conflict,
  unauthorized,
  payment,
  rateLimited,
  server,
}

/// A failure with a friendly message and an optional machine code
/// (e.g. promo reasons like `min_order`).
class AppFailure implements Exception {
  const AppFailure(this.kind, this.message, {this.code});

  const AppFailure.offline()
      : kind = FailureKind.offline,
        message = "You're offline. Showing what we saved earlier.",
        code = 'offline';

  const AppFailure.server([String? message])
      : kind = FailureKind.server,
        message = message ?? 'Something went wrong on our side. Please try again.',
        code = 'server';

  const AppFailure.notFound([String? message])
      : kind = FailureKind.notFound,
        message = message ?? "We couldn't find that.",
        code = 'not_found';

  const AppFailure.validation(this.message, {this.code}) : kind = FailureKind.validation;

  const AppFailure.conflict(this.message, {this.code}) : kind = FailureKind.conflict;

  const AppFailure.unauthorized([String? message])
      : kind = FailureKind.unauthorized,
        message = message ?? 'Please log in again.',
        code = 'unauthorized';

  final FailureKind kind;
  final String message;
  final String? code;

  bool get isOffline => kind == FailureKind.offline;

  @override
  String toString() => 'AppFailure($kind, $code, $message)';
}

/// Result of a repository call.
sealed class AppResult<T> {
  const AppResult();

  const factory AppResult.ok(T value) = Ok<T>;
  const factory AppResult.err(AppFailure failure) = Err<T>;

  bool get isOk => this is Ok<T>;

  T? get valueOrNull => switch (this) {
        Ok<T>(:final value) => value,
        Err<T>() => null,
      };

  AppFailure? get failureOrNull => switch (this) {
        Ok<T>() => null,
        Err<T>(:final failure) => failure,
      };

  /// Returns the value or throws the [AppFailure] (for providers that want
  /// AsyncValue error states).
  T unwrap() => switch (this) {
        Ok<T>(:final value) => value,
        Err<T>(:final failure) => throw failure,
      };

  AppResult<R> map<R>(R Function(T value) f) => switch (this) {
        Ok<T>(:final value) => AppResult.ok(f(value)),
        Err<T>(:final failure) => AppResult.err(failure),
      };

  R fold<R>(R Function(T value) ok, R Function(AppFailure failure) err) => switch (this) {
        Ok<T>(:final value) => ok(value),
        Err<T>(:final failure) => err(failure),
      };
}

final class Ok<T> extends AppResult<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends AppResult<T> {
  const Err(this.failure);
  final AppFailure failure;
}
