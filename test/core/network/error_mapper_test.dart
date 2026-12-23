import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:healthcare/core/error/failure.dart';
import 'package:healthcare/core/network/error_mapper.dart';
import 'package:http/http.dart' show ClientException, RequestAbortedException;
import 'package:supabase_flutter/supabase_flutter.dart';

/// Builds a [PostgrestException] with the given [code].
PostgrestException postgrest(String? code) =>
    PostgrestException(message: 'm', code: code);

/// Builds a [StorageException] with the given [statusCode].
StorageException storage(String? statusCode) =>
    StorageException('m', statusCode: statusCode);

/// Builds a [FunctionsHttpException] with the given [status].
FunctionException function(int status) =>
    FunctionsHttpException(status: status);

void main() {
  /// Declares one test asserting that [error] maps to [expected].
  void expectMaps(String name, Object error, Failure expected) {
    test('$name -> ${expected.runtimeType}', () {
      expect(mapError(error), expected);
    });
  }

  group('transport', () {
    expectMaps(
      'TimeoutException',
      TimeoutException('t'),
      const TimeoutFailure(),
    );
    expectMaps(
      'SocketException',
      const SocketException('s'),
      const NetworkFailure(),
    );
    expectMaps('ClientException', ClientException('c'), const NetworkFailure());
    expectMaps(
      'RequestAbortedException',
      RequestAbortedException(),
      const NetworkFailure(),
    );
  });

  group('auth', () {
    expectMaps(
      'AuthRetryableFetchException is matched before AuthException',
      AuthRetryableFetchException(),
      const NetworkFailure(),
    );
    expectMaps(
      'AuthRetryableFetchException from a 5xx',
      AuthRetryableFetchException(statusCode: '503'),
      const NetworkFailure(),
    );
    expectMaps(
      'AuthException',
      const AuthException('a'),
      const UnauthorizedFailure(),
    );
    expectMaps(
      'AuthApiException',
      const AuthApiException('a', statusCode: '400'),
      const UnauthorizedFailure(),
    );
    expectMaps(
      'AuthSessionMissingException',
      AuthSessionMissingException(),
      const UnauthorizedFailure(),
    );
  });

  group('postgrest', () {
    expectMaps('PGRST301', postgrest('PGRST301'), const UnauthorizedFailure());
    expectMaps('PGRST303', postgrest('PGRST303'), const UnauthorizedFailure());
    expectMaps(
      'HTTP 401 fallback code',
      postgrest('401'),
      const UnauthorizedFailure(),
    );
    expectMaps('42501', postgrest('42501'), const ForbiddenFailure());
    expectMaps('PGRST116', postgrest('PGRST116'), const NotFoundFailure());
    expectMaps('23505', postgrest('23505'), const ConflictFailure());
    expectMaps('other code', postgrest('22P02'), const UnknownFailure());
    expectMaps('null code', postgrest(null), const UnknownFailure());
  });

  group('storage', () {
    expectMaps('401', storage('401'), const UnauthorizedFailure());
    expectMaps('403', storage('403'), const ForbiddenFailure());
    expectMaps('404', storage('404'), const NotFoundFailure());
    expectMaps('409', storage('409'), const ConflictFailure());
    expectMaps(
      'SocketException',
      storage('SocketException'),
      const NetworkFailure(),
    );
    expectMaps(
      'ClientException',
      storage('ClientException'),
      const NetworkFailure(),
    );
    expectMaps('500', storage('500'), const UnknownFailure());
    expectMaps('null status', storage(null), const UnknownFailure());
  });

  group('functions', () {
    expectMaps(
      'FunctionsFetchException',
      const FunctionsFetchException(),
      const NetworkFailure(),
    );
    expectMaps('401', function(401), const UnauthorizedFailure());
    expectMaps('403', function(403), const ForbiddenFailure());
    expectMaps('404', function(404), const NotFoundFailure());
    expectMaps('409', function(409), const ConflictFailure());
    expectMaps(
      'relay 401',
      const FunctionsRelayException(status: 401),
      const UnauthorizedFailure(),
    );
    expectMaps('500', function(500), const UnknownFailure());
  });

  group('anything else', () {
    expectMaps(
      'FormatException',
      const FormatException('f'),
      const UnknownFailure(),
    );
    expectMaps('plain object', Object(), const UnknownFailure());
    expectMaps('StateError', StateError('s'), const UnknownFailure());
  });
}
