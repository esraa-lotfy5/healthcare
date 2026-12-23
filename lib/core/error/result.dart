import 'failure.dart';

/// The outcome of an operation that can fail in an expected way.
///
/// Repositories return a [Result] instead of throwing. Switch over it
/// exhaustively; never add a `default` branch.
sealed class Result<T> {
  /// Creates a result.
  const Result();
}

/// A successful outcome holding [data].
final class Success<T> extends Result<T> {
  /// Creates a success wrapping [data].
  const Success(this.data);

  /// The value produced by the operation.
  final T data;
}

/// A failed outcome holding a typed [failure].
final class FailureResult<T> extends Result<T> {
  /// Creates a failed result wrapping [failure].
  const FailureResult(this.failure);

  /// Why the operation failed.
  final Failure failure;
}
