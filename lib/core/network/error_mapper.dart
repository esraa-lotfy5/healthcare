import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' show ClientException;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../error/failure.dart';

/// Maps an error thrown by the Supabase SDK or the transport to a [Failure].
///
/// Types and codes were checked against gotrue 2.27.4, postgrest 2.9.2,
/// storage_client 2.8.1 and functions_client 2.7.2. Case order matters:
/// subtypes must come before their supertypes.
Failure mapError(Object error) => switch (error) {
  TimeoutException() => const TimeoutFailure(),

  // Transport failures. RequestAbortedException is a ClientException.
  SocketException() || ClientException() => const NetworkFailure(),

  // GoTrue throws this for transport errors and for 5xx responses. It extends
  // AuthException, so it must be matched first.
  AuthRetryableFetchException() => const NetworkFailure(),
  AuthException() => const UnauthorizedFailure(),

  // PGRST301: JWT invalid. PGRST303: JWT claims invalid (expired) on
  // PostgREST 12+. '401': postgrest-dart falls back to the HTTP status as the
  // code when the body has no code, e.g. a gateway rejecting the API key.
  PostgrestException(code: 'PGRST301' || 'PGRST303' || '401') =>
    const UnauthorizedFailure(),
  PostgrestException(code: '42501') => const ForbiddenFailure(),
  PostgrestException(code: 'PGRST116') => const NotFoundFailure(),
  PostgrestException(code: '23505') => const ConflictFailure(),

  // storage_client stores the HTTP status as a string. When no response was
  // received it stores the runtime type of the transport error instead.
  StorageException(statusCode: '401') => const UnauthorizedFailure(),
  StorageException(statusCode: '403') => const ForbiddenFailure(),
  StorageException(statusCode: '404') => const NotFoundFailure(),
  StorageException(statusCode: '409') => const ConflictFailure(),
  StorageException(statusCode: 'SocketException' || 'ClientException') =>
    const NetworkFailure(),

  // FunctionsFetchException means no response was received (status 0).
  FunctionsFetchException() => const NetworkFailure(),
  FunctionException(status: 401) => const UnauthorizedFailure(),
  FunctionException(status: 403) => const ForbiddenFailure(),
  FunctionException(status: 404) => const NotFoundFailure(),
  FunctionException(status: 409) => const ConflictFailure(),

  _ => const UnknownFailure(),
};
