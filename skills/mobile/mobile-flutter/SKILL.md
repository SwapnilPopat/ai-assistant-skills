---
name: mobile-flutter
description: Cross-platform mobile (and beyond) development with Flutter and Dart. Use when building, reviewing, or refactoring Flutter apps targeting iOS, Android, web, and desktop, including widget design, state management (Riverpod/Bloc), async patterns, platform channels, and release builds.
source: self
---

# Mobile Flutter

Production-grade Flutter engineering with Dart 3, sound null safety, and the modern Flutter stack.

## When to Use

- Building or reviewing Flutter apps for iOS, Android, web, or desktop from a single codebase
- Designing widget trees, state management, and navigation
- Integrating native platform code via platform channels, Pigeon, or FFI
- Optimizing rendering, build, and bundle size for Flutter
- Setting up release builds for the App Store, Play Store, and other targets

## Toolchain Defaults

- Flutter: latest stable channel; Dart 3 with sound null safety
- IDE: Android Studio / VS Code with Flutter and Dart plugins
- Linting: `flutter_lints` (start), then `very_good_analysis` for stricter rules
- State management: Riverpod (preferred for new apps) or Bloc; avoid raw `setState` for cross-screen state
- Navigation: `go_router` (declarative, deep-link friendly)
- Networking: `dio` or `http` + `retrofit` codegen; `freezed` + `json_serializable` for models
- Persistence: `drift` (SQL), `isar`, or `shared_preferences`/`flutter_secure_storage` for small data
- DI: `get_it` + `injectable`, or Riverpod providers
- Testing: `flutter_test`, `mocktail`, `integration_test`, `golden_toolkit`/`alchemist`

## Architecture Rules

1. Use a layered architecture: `presentation` (widgets + controllers) → `domain` (entities, use cases) → `data` (repositories, sources). Domain has no Flutter imports.
2. Prefer `ConsumerWidget`/`HookConsumerWidget` (Riverpod) or `BlocBuilder` (Bloc) over `StatefulWidget` for cross-cutting state.
3. Keep widgets pure functions of state; side effects live in providers/blocs/notifiers.
4. Use `freezed` for immutable models and sealed unions (`Result`, `UiState`).
5. Inject dependencies through providers or `get_it`; do not call singletons from widgets directly.
6. Treat `BuildContext` as short-lived; never store it across async gaps without `mounted`/`context.mounted` checks.

## Widget Rules

- Make widgets `const` wherever possible — it is the cheapest performance win in Flutter.
- Split large `build` methods into small widgets to keep rebuild scopes tight.
- Use `ListView.builder`/`SliverList` with `itemExtent` or `prototypeItem` for large lists.
- Use `RepaintBoundary` around expensive subtrees that change independently.
- Prefer `LayoutBuilder` and `MediaQuery` selectors (`MediaQuery.sizeOf`) to avoid over-rebuilding.
- Hoist `controller`, `key`, and `Animation` objects into `State` or providers; never recreate them in `build`.

## Async, Streams, and Errors

- Use `Future`/`Stream` with `await`/`async*`; avoid blocking the UI isolate.
- For heavy CPU work use `compute()` or a long-lived `Isolate` with message passing.
- Cancel work tied to widgets in `dispose()`; for providers, use `ref.onDispose`.
- Map exceptions to a domain `Failure`/`Result` type at the repository boundary; never let raw `DioError`/`HttpException` reach the UI.
- Always handle the loading, error, and empty states explicitly; avoid spinner-only screens.

## Platform Integration

- Cross-platform code first; isolate platform code behind a typed interface.
- Use Pigeon to generate type-safe platform channel code; avoid hand-rolled `MethodChannel` boilerplate.
- Use `flutter_isolate`/`isolate` for compute, FFI for performance-critical native interop.
- Permissions: request just-in-time using `permission_handler`; provide rationale UI.
- Respect platform conventions (Material on Android, Cupertino on iOS) using adaptive widgets where it improves UX.

## Performance

- Profile in release mode using DevTools (Performance, CPU, Memory, Widget Inspector).
- Watch the Raster and UI threads; target 16ms per frame (8ms on 120Hz devices).
- Use `--profile` builds for measurement; never benchmark in debug.
- Enable `--obfuscate --split-debug-info` for release; ship symbols to your crash reporter.
- Use deferred components (Android) and tree-shaking; audit bundle size with `flutter build apk --analyze-size`.
- Image pipeline: provide correctly sized assets, use `cached_network_image`, and consider `precacheImage` for above-the-fold.

## Security

- Use `flutter_secure_storage` (Keychain/Keystore) for tokens; never `shared_preferences` for secrets.
- Pin TLS certificates for sensitive endpoints (custom `HttpClient`/`Dio` interceptor).
- Obfuscate release builds; strip logs from release using `flutter_dotenv`/build flags.
- Validate deep link inputs from `go_router`/`uni_links`; reject unexpected hosts/paths.
- Keep dependencies patched; run `dart pub outdated` and `flutter pub deps` regularly.

## Testing

- Unit-test domain and data layers with no Flutter imports; use `mocktail` for fakes.
- Widget tests for every reusable widget and screen; pump with realistic providers.
- Golden tests for critical UI; gate visual regressions in CI.
- `integration_test` for end-to-end flows on real devices in CI (Firebase Test Lab, BrowserStack, etc.).
- Use `riverpod`'s `ProviderContainer` overrides or `BlocTest` for deterministic state tests.

## Release & Distribution

- Android: build App Bundle (`flutter build appbundle --release`), sign with Play App Signing.
- iOS: build via Xcode/Fastlane/Codemagic; use TestFlight before App Store submission.
- Web: enable `--release --web-renderer canvaskit` (or `auto`) based on target audience.
- Desktop: codesign and notarize macOS builds; sign Windows builds with EV cert when possible.
- CI: Codemagic, GitHub Actions, or Bitrise; cache `~/.pub-cache` and the Flutter SDK.

## Anti-Patterns

- Calling `setState` after `await` without checking `mounted`
- Rebuilding entire screens because a single field changed (split state)
- Putting business logic inside `build` methods
- Using `GlobalKey` to share state across screens (use providers)
- Returning `dynamic` or `Map<String, dynamic>` from repositories instead of typed models
- Shipping debug `print` statements; use a proper logger gated by build mode
- Skipping `dispose()` for controllers/streams/animations
- Using `Future.delayed` to "fix" race conditions

## Review Checklist

- [ ] Flutter/Dart versions are current and CI uses the same channel
- [ ] Lints (`very_good_analysis` or equivalent) pass with zero warnings
- [ ] Widgets are `const` where possible and split into small units
- [ ] State management is consistent (Riverpod or Bloc) across the codebase
- [ ] All async code handles loading/error/empty states and respects `mounted`
- [ ] Secrets stored in secure storage; release builds obfuscated with split debug info
- [ ] Tests: unit + widget + golden + integration coverage on critical paths
- [ ] Bundle size and frame timings measured in release mode
