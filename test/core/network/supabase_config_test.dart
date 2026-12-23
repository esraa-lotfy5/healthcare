import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:healthcare/core/network/supabase_initializer.dart';

/// Builds an unsigned JWT-shaped string whose payload has the given [role].
String jwtWithRole(String role) {
  String part(Map<String, Object> json) =>
      base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  return '${part({'alg': 'HS256'})}.${part({'role': role})}.signature';
}

void main() {
  const url = 'https://abc.supabase.co';

  test('accepts an https URL and a publishable key', () {
    final config = SupabaseConfig.validated(
      url: url,
      publishableKey: 'sb_publishable_x',
    );

    expect(config.url, url);
    expect(config.publishableKey, 'sb_publishable_x');
  });

  test('accepts a legacy anon JWT key', () {
    expect(
      () => SupabaseConfig.validated(
        url: url,
        publishableKey: jwtWithRole('anon'),
      ),
      returnsNormally,
    );
  });

  test('accepts http on localhost for local development', () {
    expect(
      () => SupabaseConfig.validated(
        url: 'http://127.0.0.1:54321',
        publishableKey: 'sb_publishable_x',
      ),
      returnsNormally,
    );
  });

  for (final badUrl in ['', 'abc.supabase.co', 'http://abc.supabase.co']) {
    test('rejects URL "$badUrl"', () {
      expect(
        () => SupabaseConfig.validated(url: badUrl, publishableKey: 'k'),
        throwsStateError,
      );
    });
  }

  test('rejects an empty key', () {
    expect(
      () => SupabaseConfig.validated(url: url, publishableKey: ''),
      throwsStateError,
    );
  });

  test('rejects a secret key', () {
    expect(
      () => SupabaseConfig.validated(url: url, publishableKey: 'sb_secret_x'),
      throwsStateError,
    );
  });

  test('rejects a legacy service_role JWT', () {
    expect(
      () => SupabaseConfig.validated(
        url: url,
        publishableKey: jwtWithRole('service_role'),
      ),
      throwsStateError,
    );
  });
}
