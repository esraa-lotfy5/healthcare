/// Typed, message-free failures produced at the network boundary.
///
/// A [Failure] carries no user-facing text: the presentation layer decides how
/// to describe it (and localizes it there). Switch over it exhaustively; never
/// add a `default` branch.
library;

/// Base type for every expected failure that a repository can return.
sealed class Failure {
  /// Creates a failure. Subclasses carry no fields.
  const Failure();

  /// Two failures are equal when they are the same subtype.
  @override
  bool operator ==(Object other) => other.runtimeType == runtimeType;

  /// Hash code derived from the subtype, consistent with [operator ==].
  @override
  int get hashCode => runtimeType.hashCode;

  /// Returns the subtype name only; never includes server messages, which may
  /// contain patient data.
  @override
  String toString() => '$runtimeType';
}

/// The request could not reach the server (offline, DNS, socket, TLS).
final class NetworkFailure extends Failure {
  /// Creates a [NetworkFailure].
  const NetworkFailure();
}

/// The request did not complete in time. A write may still have succeeded.
final class TimeoutFailure extends Failure {
  /// Creates a [TimeoutFailure].
  const TimeoutFailure();
}

/// The session is missing, invalid or expired (HTTP 401 or an auth error).
final class UnauthorizedFailure extends Failure {
  /// Creates an [UnauthorizedFailure].
  const UnauthorizedFailure();
}

/// The user is authenticated but not allowed to do this (HTTP 403, RLS 42501).
final class ForbiddenFailure extends Failure {
  /// Creates a [ForbiddenFailure].
  const ForbiddenFailure();
}

/// The requested row or object does not exist or is not visible to the user.
final class NotFoundFailure extends Failure {
  /// Creates a [NotFoundFailure].
  const NotFoundFailure();
}

/// The write clashes with existing data (HTTP 409, unique violation 23505).
final class ConflictFailure extends Failure {
  /// Creates a [ConflictFailure].
  const ConflictFailure();
}

/// Any failure that does not match a known category.
final class UnknownFailure extends Failure {
  /// Creates an [UnknownFailure].
  const UnknownFailure();
}
