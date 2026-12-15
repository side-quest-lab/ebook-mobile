# AGENTS.md — ebook_mobile

Orientation for coding agents working in this repository. Keep this file updated as real architecture, tooling, and conventions are added.

## Project snapshot

- **Type**: Single Flutter mobile app (`ebook_mobile`, Android + iOS only; no monorepo).
- **SDKs**: Flutter `3.50.3` (`>=3.47.0`), Dart `^3.14.3`.
- **Entrypoint**: `lib/main.dart` builds `MainApp` from `lib/app/app.dart`.
- **UI package**: Uses `package:material_ui/material_ui.dart` (`material_ui: ^1.1.0`) instead of `package:flutter/material.dart`. Match this import across `lib/` and tests.
- **Platforms**:
  - Android: Kotlin Gradle DSL (`android/app/build.gradle.kts`), namespace & `applicationId` `com.ebook.ebook_mobile`, JVM 17.
  - iOS: `ios/Runner` using `UIScene` lifecycle (`SceneDelegate.swift` + `AppDelegate.swift`), tests in `ios/RunnerTests/RunnerTests.swift`.

## Code layout

- `lib/app/` wires dependencies, accepts platform auth links, and coordinates navigation.
- `lib/core/` holds the API transport, theme, and widgets shared across features.
- `lib/features/` groups auth, catalog, home, and profile. The auth controller owns the in-memory session and token refresh.

## Common commands

```bash
flutter pub get                                    # install dependencies
flutter run                                        # run on connected device/emulator
dart format --output=none --set-exit-if-changed .  # check formatting
dart fix --apply                                   # apply automated lint fixes
flutter analyze                                    # static analysis (must be clean)
flutter test                                       # run tests
flutter test test/path/to/file_test.dart           # run a single test file
```

## Verification before finishing

1. Run `dart fix --apply` if lints changed, then `dart format .` on modified Dart files.
2. Run `flutter analyze` and ensure `No issues found!`.
3. Run `flutter test`.

## Linting & conventions

- `analysis_options.yaml` includes `package:flutter_lints/flutter.yaml` (`flutter_lints: ^6.0.0`) and excludes `build/**`, `android/**`, `ios/**`.
- Use `flutter pub add <pkg>` / `flutter pub add --dev <pkg>` instead of manually picking dependency versions in `pubspec.yaml`.
- Do not introduce state management, routing, networking, storage, or codegen packages unless requested.
- Do not hand-edit generated files (`.metadata`, `ios/Runner/GeneratedPluginRegistrant.*`, `ios/Flutter/Generated.xcconfig`, `.dart_tool/`, `build/`).
