/// The single place for app configuration and start-up.
///
/// `main()` awaits [AppConfig.initialize] before `runApp`. Future start-up
/// steps (Firebase, notifications) belong in [AppConfig.initialize] too.
library;

import 'dart:convert';

import 'package:flutter/widgets.dart' show WidgetsFlutterBinding;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../network/secure_session_storage.dart';

/// Supabase connection settings, read from `--dart-define-from-file=env.json`.
final class SupabaseConfig {
  const SupabaseConfig._({required this.url, required this.publishableKey});

  /// Validates [url] and [publishableKey] and returns a config.
  ///
  /// Throws a [StateError] when a value is missing, the URL is not an absolute
  /// http(s) URL, or the key is a secret or `service_role` key. These keys
  /// bypass RLS and must never ship in the app.
  factory SupabaseConfig.validated({
    required String url,
    required String publishableKey,
  }) {
    final uri = Uri.tryParse(url);
    final isHttps = uri != null && uri.isScheme('https') && uri.host.isNotEmpty;
    final isLocalHttp =
        uri != null && uri.isScheme('http') && _isLocalHost(uri.host);
    if (!isHttps && !isLocalHttp) {
      throw StateError(
        'SUPABASE_URL must be an https URL (http is allowed for localhost). '
        'Run with --dart-define-from-file=env.json.',
      );
    }
    if (publishableKey.isEmpty) {
      throw StateError(
        'SUPABASE_PUBLISHABLE_KEY is missing. '
        'Run with --dart-define-from-file=env.json.',
      );
    }
    if (publishableKey.startsWith('sb_secret_') ||
        _isServiceRoleJwt(publishableKey)) {
      throw StateError(
        'SUPABASE_PUBLISHABLE_KEY is a secret key. Use the publishable key.',
      );
    }
    return SupabaseConfig._(url: url, publishableKey: publishableKey);
  }

  /// Reads and validates the values compiled in with `--dart-define`.
  factory SupabaseConfig.fromEnvironment() => SupabaseConfig.validated(
    url: const String.fromEnvironment('SUPABASE_URL'),
    publishableKey: const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
  );

  /// The project URL, for example `https://<ref>.supabase.co`.
  final String url;

  /// The publishable (or legacy anon) key. Safe to ship; RLS protects data.
  final String publishableKey;

  /// Returns whether [host] points at the developer's own machine.
  static bool _isLocalHost(String host) =>
      host == 'localhost' || host == '127.0.0.1' || host == '10.0.2.2';

  /// Returns whether [key] is a legacy JWT key whose `role` is `service_role`.
  static bool _isServiceRoleJwt(String key) {
    final parts = key.split('.');
    if (parts.length != 3) return false;
    try {
      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final claims = jsonDecode(payload);
      return claims is Map && claims['role'] == 'service_role';
    } on FormatException {
      return false;
    }
  }
}

/// Initializes the Supabase SDK once at app start-up.
abstract final class SupabaseInitializer {
  /// Initializes Supabase with [config] (from the environment by default) and
  /// stores the session with [sessionStorage] (secure storage by default).
  ///
  /// SDK debug logging is turned off so request URLs, headers and errors that
  /// may contain tokens or patient data never reach the console. The SDK
  /// refreshes tokens itself.
  static Future<void> initialize({
    SupabaseConfig? config,
    LocalStorage? sessionStorage,
  }) async {
    final effectiveConfig = config ?? SupabaseConfig.fromEnvironment();
    await Supabase.initialize(
      url: effectiveConfig.url,
      publishableKey: effectiveConfig.publishableKey,
      authOptions: FlutterAuthClientOptions(
        localStorage: sessionStorage ?? SecureSessionStorage(),
      ),
      debug: false,
    );
  }
}

/// Runs every start-up step, in order, before the first frame.
abstract final class AppConfig {
  /// Binds Flutter to the engine, then initializes Supabase.
  ///
  /// The binding must exist first because plugins (secure storage) use
  /// platform channels. Throws a [StateError] when the Supabase config from
  /// `env.json` is missing or invalid.
  static Future<void> initialize() async {
    WidgetsFlutterBinding.ensureInitialized();
    await SupabaseInitializer.initialize();
  }
}
