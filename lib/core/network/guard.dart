import 'dart:async';

import '../error/failure.dart';
import '../error/result.dart';
import 'error_mapper.dart';

/// Default time a single guarded call may take before it fails.
const Duration defaultRequestTimeout = Duration(seconds: 20);

/// Runs [call] and converts its outcome into a [Result].
///
/// This is the only place that catches server exceptions. Only [Exception]s
/// are caught and mapped with [mapError]; [Error]s (bugs such as a bad cast or
/// a null check) propagate so they crash loudly and reach crash reporting.
///
/// After [timeout] the result is a [TimeoutFailure], but the underlying request
/// is not cancelled. A timed-out write may still have been applied on the
/// server, so callers must never replay a write automatically.
///
/// Nothing about the call, its arguments or the error is logged here.
Future<Result<T>> guard<T>(
  Future<T> Function() call, {
  Duration timeout = defaultRequestTimeout,
}) async {
  try {
    final data = await call().timeout(timeout);
    return Success(data);
  } on Exception catch (error) {
    return FailureResult(mapError(error));
  }
}
