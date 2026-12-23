import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:healthcare/core/error/failure.dart';
import 'package:healthcare/core/error/result.dart';
import 'package:healthcare/core/network/guard.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('returns Success with the value on success', () async {
    final result = await guard(() async => 42);

    expect(result, isA<Success<int>>().having((s) => s.data, 'data', 42));
  });

  test('maps an Exception to FailureResult', () async {
    final result = await guard<int>(
      () async => throw const PostgrestException(message: 'm', code: '42501'),
    );

    expect(
      result,
      isA<FailureResult<int>>().having(
        (f) => f.failure,
        'failure',
        const ForbiddenFailure(),
      ),
    );
  });

  test('maps an Exception thrown synchronously by the call', () async {
    final result = await guard<int>(() => throw const AuthException('a'));

    expect(
      result,
      isA<FailureResult<int>>().having(
        (f) => f.failure,
        'failure',
        const UnauthorizedFailure(),
      ),
    );
  });

  test('returns TimeoutFailure when the call exceeds the timeout', () async {
    final never = Completer<int>();

    final result = await guard(
      () => never.future,
      timeout: const Duration(milliseconds: 10),
    );

    expect(
      result,
      isA<FailureResult<int>>().having(
        (f) => f.failure,
        'failure',
        const TimeoutFailure(),
      ),
    );
  });

  test('uses a 20 second default timeout', () {
    expect(defaultRequestTimeout, const Duration(seconds: 20));
  });

  test('rethrows an Error instead of returning a Result', () async {
    await expectLater(
      guard<int>(() async => throw StateError('bug')),
      throwsStateError,
    );
  });

  test('rethrows a TypeError from a bad cast', () async {
    Object value = 'not an int';

    await expectLater(
      guard<int>(() async => value as int),
      throwsA(isA<TypeError>()),
    );
  });
}
