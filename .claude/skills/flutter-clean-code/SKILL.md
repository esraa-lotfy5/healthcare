---
name: flutter-clean-code
description: Clean code, per-layer unit tests with mocktail, widget tests and code comments for senior-level Flutter work. Use when writing, refactoring or reviewing Flutter/Dart code.
---

# Flutter Clean Code

Audience: a Flutter developer with 5+ years of experience. Skip basics. Explain trade-offs briefly when a choice is not obvious.

If the project already follows other conventions, follow the project and point out conflicts.

## Architecture
- Feature-first: `lib/features/<feature>/` with `presentation`, `domain`, `data`. Shared code in `lib/core/`.
- Dependencies: presentation and data depend on domain. Domain has no Flutter imports.
- Repositories are the single source of truth and the only write path.
- Add an abstraction or use case only when it earns its place.

## State (Riverpod)
- One Notifier/AsyncNotifier per screen or feature, with immutable state.
- `ref.watch` (with `select`) in build, `ref.read` in callbacks, `ref.listen` for side effects.
- Derive values instead of storing them.

## Dart
- Sealed classes with exhaustive `switch`; no `default` on sealed types.
- Avoid `dynamic`, unchecked `!` and careless `late`.
- Expected failures are typed results. Never swallow exceptions.
- Names say intent. No `utils` or `helpers` dumping grounds.

## Widgets
- Extract widget classes, not `_buildX()` methods.
- No business logic or I/O in `build`.
- Use `const`, lazy list builders, and dispose controllers and subscriptions.
- After an `await`, check `context.mounted` before using `context`.
- Colors, spacing and text styles come from the theme. User-facing strings come from l10n.

## Comments
- Write a `///` doc comment in English above every function and method, saying what it does.
- In UI code, write a short `//` comment above every widget in the tree saying what it is on screen, for example `// Screen title` or `// Button that submits the login form`.
- Update or remove comments when the code changes.

## Unit tests (required for every layer of every feature)
- Use `mocktail` (in `dev_dependencies`) to mock dependencies.
- data: repositories, data sources and model mapping.
- domain: use cases, entities and business rules.
- presentation: Notifiers, using `ProviderContainer` with overrides.
- Mirror `lib/` under `test/`, with files named `*_test.dart`.
- Cover success, failure and edge cases. Verify important interactions with `verify`.
- Call `registerFallbackValue` when `any()` is used with a custom type.

## Widget tests (required for every screen and reusable widget)
- Cover loading, empty, error and content states.
- Cover user interactions such as taps and text input.
- Override providers with mocktail mocks. No real network or database.

## Before finishing
- A feature is not done until its unit and widget tests exist and pass.
- A bug fix starts with a failing test.
- Run `dart format .`, `flutter analyze` and `flutter test`, and report what failed.