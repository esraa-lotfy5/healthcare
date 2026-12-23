# Healthcare app

Flutter app (Android and iOS) for three roles: **doctor**, **patient** and
**caregiver**. Domains: medications, reminders, lab results. The data is
patient health data: treat every row as sensitive.

## Stack
- Backend: **Supabase** (`supabase_flutter`). Firebase comes later for **FCM
  and Crashlytics only**; never use it for data or auth.
- State and DI: **Riverpod** (`flutter_riverpod`).
- HTTP: the Supabase SDK and `package:http` only. **No Dio, no custom HTTP
  client.**
- Session storage: `flutter_secure_storage` via `SecureSessionStorage`.
- Tests: `flutter_test` + `mocktail`.

## Network layer (`lib/core/`)
- `core/error/failure.dart`: sealed `Failure` with final subclasses
  `NetworkFailure`, `TimeoutFailure`, `UnauthorizedFailure`, `ForbiddenFailure`,
  `NotFoundFailure`, `ConflictFailure`, `UnknownFailure`. No message strings and
  no localization. The UI maps failures to localized text.
- `core/error/result.dart`: sealed `Result<T>` = `Success<T>(data)` |
  `FailureResult<T>(failure)`. Switch exhaustively, with no `default`.
- `core/network/error_mapper.dart`: `mapError(Object)` maps SDK exceptions to
  `Failure`. Keep subtype cases before supertype cases
  (`AuthRetryableFetchException` before `AuthException`,
  `FunctionsFetchException` before `FunctionException`). Re-check codes against
  the package sources when upgrading Supabase packages.
- `core/network/guard.dart`: `guard(() => ..., timeout:)`, default 20 s. It is
  the **only** place that catches server exceptions. It catches `Exception`
  only, so `Error`s (bugs) crash loudly. Data sources call the SDK inside
  `guard` and return `Result`; nothing above them sees SDK exceptions.
- `core/network/secure_session_storage.dart`: `LocalStorage` on secure storage.
- `core/network/supabase_provider.dart`: `supabaseClientProvider`. Override it
  in tests.

## App configuration and start-up (`lib/core/config/app_config.dart`)
- The single place for configuration and start-up. `main()` awaits
  `AppConfig.initialize()`, then calls `runApp(ProviderScope(...))`.
- `AppConfig.initialize()` calls `WidgetsFlutterBinding.ensureInitialized()`,
  then `SupabaseInitializer.initialize()`. Add future start-up steps (Firebase,
  notifications) here, not in `main.dart`.
- `SupabaseConfig` validates the URL and key; `SupabaseInitializer` sets up
  Supabase with `SecureSessionStorage`.

## Rules
- URL and publishable key come from `--dart-define-from-file=env.json`
  (`SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`). `env.json` is git-ignored and
  `env.example.json` is committed. **Never use the `service_role` or
  `sb_secret_` key** in the app; `SupabaseConfig` rejects them at start-up.
- **Never log** tokens, sessions, request or response bodies, server error
  messages, or any patient data. SDK debug logging stays off (`debug: false`).
  `Failure.toString()` prints only the type.
- The SDK refreshes tokens. **Do not write refresh logic.**
- **Never replay writes automatically.** A timed-out write may have succeeded on
  the server. (The SDK itself retries only GET/HEAD on 503/520.)
- UI, navigation and localization stay **out of `lib/core`**.
- Write an English `///` doc comment on every function and method.
- Run `dart format .`, `flutter analyze` and `flutter test` before finishing.

## Rules for later steps
- **RLS-safe writes:** data sources call `.select().single()` on updates and
  deletes. An update or delete that RLS filters out affects 0 rows and returns
  no error. With `.single()` it fails with `PGRST116` (`NotFoundFailure`), so it
  is never reported as success.
- **Offline dose confirmations** will be queued locally with **client-generated
  UUIDs** and sent with **upsert** on that id. This makes a retried send
  idempotent, which is the only safe way to resend a write that may already
  have succeeded. The user or the queue triggers it explicitly; `guard` never
  does it automatically.
