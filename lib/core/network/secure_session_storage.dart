import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Persists the Supabase auth session in the Keychain (iOS) or in
/// Keystore-backed encrypted storage (Android) instead of SharedPreferences.
///
/// The SDK passes the whole serialized session (access and refresh tokens) as
/// a single string. This class never logs or inspects it.
final class SecureSessionStorage extends LocalStorage {
  /// Creates the storage. Pass [storage] to inject a fake in tests.
  ///
  /// On iOS the default uses `first_unlock_this_device`, so a background token
  /// refresh (for example from a reminder) works after the first unlock, and
  /// the item is never restored to another device from a backup.
  SecureSessionStorage({
    FlutterSecureStorage? storage,
    this.storageKey = defaultStorageKey,
  }) : _storage =
           storage ??
           const FlutterSecureStorage(
             iOptions: IOSOptions(
               accessibility: KeychainAccessibility.first_unlock_this_device,
             ),
           );

  /// Key under which the serialized session is stored.
  static const String defaultStorageKey = 'supabase_session';

  /// Key used for every read and write of the session.
  final String storageKey;

  final FlutterSecureStorage _storage;

  /// Does nothing: flutter_secure_storage needs no setup.
  @override
  Future<void> initialize() async {}

  /// Returns whether a session is stored.
  @override
  Future<bool> hasAccessToken() => _storage.containsKey(key: storageKey);

  /// Returns the stored serialized session, or null when there is none.
  ///
  /// The SDK names this "access token", but it is the whole session string.
  @override
  Future<String?> accessToken() => _storage.read(key: storageKey);

  /// Deletes the stored session, for example on sign-out.
  @override
  Future<void> removePersistedSession() => _storage.delete(key: storageKey);

  /// Stores [persistSessionString], replacing any previous session.
  @override
  Future<void> persistSession(String persistSessionString) =>
      _storage.write(key: storageKey, value: persistSessionString);
}
