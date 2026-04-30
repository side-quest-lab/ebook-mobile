# AGENTS.md — E-Book Library Mobile App

## Commands

```bash
flutter pub get              # install dependencies
flutter run                  # debug build on connected device / emulator
flutter analyze              # static analysis (lint + type errors)
flutter test                 # run all tests
flutter build apk            # Android release build
dart run build_runner build  # codegen — run after editing @riverpod / @freezed sources
dart run build_runner watch  # continuous codegen during development
```

**Verification order:** `flutter analyze` → `flutter test`

## Code Generation

- `@riverpod` annotations generate `*.g.dart` files via `build_runner` + `riverpod_generator`.
- Every file using `part 'foo.g.dart'` depends on codegen. After editing providers in `lib/`, run `dart run build_runner build`.
- Generated files (`.g.dart`, `.freezed.dart`) are excluded from analysis in `analysis_options.yaml` — do not edit them.
- Currently active `.g.dart` files: `main.g.dart`, `app_router.g.dart`, `borrow_providers.g.dart`, `notifications_provider.g.dart`.

## Architecture

- **Package name:** `e_book_library` (note underscore — `import 'package:e_book_library/...'`).
- **Feature-first structure** under `lib/features/` — each feature folder has `presentation/screens/`, and some also have `data/` and `domain/` layers (borrow, notifications). New features should follow this pattern.
- **`lib/shared/`** — cross-feature entities (`domain/entities/entities.dart`), mock data (`data/models/mock_data.dart`), reusable widgets (`presentation/widgets/`).
- **`lib/core/`** — theme tokens (`app_colors.dart`, `app_typography.dart`, `app_spacing.dart`, `app_theme.dart`), router (`app_router.dart`), constants, animations. Never hardcode colors or spacing — use these tokens.
- **Navigation:** GoRouter defined in `core/router/app_router.dart`. Routes are in `AppRoutes` abstract class. `MainShell` is the bottom-nav scaffold wrapping Home / Library / Scanner / Stats / Profile.
- **State management:** Riverpod with codegen (`@riverpod`). Use `ConsumerWidget` / `ConsumerStatefulWidget` for widgets that read providers.

## Key Conventions

- **Linting:** `prefer_single_quotes`, `require_trailing_commas`, `avoid_print`, `use_key_in_widget_constructors`, `prefer_const_constructors`, `avoid_relative_lib_imports`.
- **Strict analyzer:** `implicit-casts: false`, `implicit-dynamic: false`, `missing_required_param: error`, `missing_return: error`.
- **Entities** use `Equatable` (not Freezed). Located in `shared/domain/entities/entities.dart` and feature-local `domain/entities/` folders.
- **Icons:** Phosphor (`phosphor_flutter`), not Material Icons for UI.
- **Assets:** declared in `pubspec.yaml` — `assets/images/`, `icons/`, `animations/`, `samples/pdfs/`, `samples/audio/`. Sample PDFs and audio are bundled for the reader / audiobook features.

## Testing

- Only one test file exists: `test/widget_test.dart`. It pumps `EBookLibraryApp` inside `ProviderScope`.
- Flutter test framework only — no additional test packages configured.

## Platform Notes

- **SDK:** Dart `^3.10.7` (Flutter 3.10+).
- **Firebase:** `firebase_core` + `firebase_auth` + `google_sign_in` configured. Platform-specific Firebase config is in `android/` and `ios/` directories.
- **Portrait-only:** App locks to portrait orientation (`main.dart`).
- **Edge-to-edge:** System UI set to edge-to-edge transparent mode.
