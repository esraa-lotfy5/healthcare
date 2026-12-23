import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthcare/core/network/secure_session_storage.dart';
import 'package:mocktail/mocktail.dart';

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  const key = SecureSessionStorage.defaultStorageKey;
  const session = '{"access_token":"a","refresh_token":"r"}';

  late MockFlutterSecureStorage storage;
  late SecureSessionStorage sut;

  setUp(() {
    storage = MockFlutterSecureStorage();
    sut = SecureSessionStorage(storage: storage);
  });

  test('initialize does not touch storage', () async {
    await sut.initialize();

    verifyZeroInteractions(storage);
  });

  group('hasAccessToken', () {
    test('returns true when a session is stored', () async {
      when(() => storage.containsKey(key: key)).thenAnswer((_) async => true);

      expect(await sut.hasAccessToken(), isTrue);
      verify(() => storage.containsKey(key: key)).called(1);
    });

    test('returns false when no session is stored', () async {
      when(() => storage.containsKey(key: key)).thenAnswer((_) async => false);

      expect(await sut.hasAccessToken(), isFalse);
    });
  });

  group('accessToken', () {
    test('returns the stored session string', () async {
      when(() => storage.read(key: key)).thenAnswer((_) async => session);

      expect(await sut.accessToken(), session);
      verify(() => storage.read(key: key)).called(1);
    });

    test('returns null when nothing is stored', () async {
      when(() => storage.read(key: key)).thenAnswer((_) async => null);

      expect(await sut.accessToken(), isNull);
    });
  });

  test('persistSession writes the session under the key', () async {
    when(
      () => storage.write(key: key, value: session),
    ).thenAnswer((_) async {});

    await sut.persistSession(session);

    verify(() => storage.write(key: key, value: session)).called(1);
    verifyNoMoreInteractions(storage);
  });

  test('removePersistedSession deletes the key', () async {
    when(() => storage.delete(key: key)).thenAnswer((_) async {});

    await sut.removePersistedSession();

    verify(() => storage.delete(key: key)).called(1);
  });

  test('uses a custom storage key when given', () async {
    sut = SecureSessionStorage(storage: storage, storageKey: 'other');
    when(() => storage.read(key: 'other')).thenAnswer((_) async => session);

    expect(await sut.accessToken(), session);
    verifyNever(() => storage.read(key: key));
  });

  test('propagates platform errors instead of swallowing them', () async {
    when(
      () => storage.read(key: key),
    ).thenAnswer((_) async => throw PlatformException(code: 'keystore'));

    await expectLater(sut.accessToken(), throwsA(isA<PlatformException>()));
  });
}
