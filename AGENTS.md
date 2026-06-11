# AGENTS.md — E-Book Library Mobile App

## Commands

```bash
flutter pub get              # install dependencies
flutter run                  # debug build on connected device / emulator
flutter analyze              # static analysis (lint + type errors)
flutter test                 # run all tests (currently only test/widget_test.dart)
flutter build apk            # Android release build
dart run build_runner build  # codegen — run after editing files with `part '… .g.dart'`
dart run build_runner watch  # continuous codegen during development
```

**Verification order:** `flutter analyze` → `flutter test`

## Code Generation

- `@riverpod` annotations generate `*.g.dart` files via `build_runner` + `riverpod_generator`.
- Every file using `part 'foo.g.dart'` depends on codegen. After editing providers in `lib/`, run `dart run build_runner build`.
- Generated files (`.g.dart`, `.freezed.dart`) are excluded from analysis in `analysis_options.yaml` — do not edit them.
- Active `.g.dart` files: `lib/main.g.dart`, `lib/core/router/app_router.g.dart`, `lib/features/auth/presentation/providers/auth_providers.g.dart`, `lib/features/borrow/presentation/providers/borrow_providers.g.dart`, `lib/features/notifications/presentation/providers/notifications_provider.g.dart`.
- `freezed` + `freezed_annotation` are declared as dependencies but no `.freezed.dart` files exist yet.

## Architecture

- **Package name:** `e_book_library` (underscore — `import 'package:e_book_library/...'`).
- **Feature-first structure** under `lib/features/` — each feature has `presentation/screens/`, some also have `data/` and `domain/` layers (auth, borrow, notifications). New features should follow this pattern.
- **`lib/shared/`** — cross-feature entities (`domain/entities/entities.dart`), mock data (`data/models/mock_data.dart`), reusable widgets (`presentation/widgets/`).
- **`lib/core/`** — theme tokens (`app_colors.dart`, `app_typography.dart`, `app_spacing.dart`, `app_theme.dart`), router (`app_router.dart`), network (`network/dio_client.dart`), constants, animations. Never hardcode colors or spacing — use these tokens.
- **Navigation:** GoRouter defined in `core/router/app_router.dart`. Routes in `AppRoutes` abstract class. `MainShell` is the bottom-nav scaffold wrapping Home / Library / Scanner / Stats / Profile.
- **State management:** Riverpod with codegen (`@riverpod`). Use `ConsumerWidget` / `ConsumerStatefulWidget` for widgets that read providers.
- **Routing resolves entities from MockData** — book detail, reader, and audio routes look up books from `MockData` lists at navigation time. There is no real backend yet.
- **Auth redirect:** GoRouter redirects unauthenticated users to `/login`; authenticated users on auth routes redirect to `/`.

## Unused-but-Declared Dependencies

These are in `pubspec.yaml` but have **zero imports** in `lib/`:
- `retrofit` — no REST client layer wired up
- `json_serializable` — no JSON serialization in use
- `freezed` / `freezed_annotation` — no frozen data classes
- `hive` / `hive_flutter` — no local DB
- `audio_service` — not imported (audio playback uses `just_audio` directly)
- `connectivity_plus` — no network checks
- `flutter_screenutil` — no screen utility calls

These are scaffolding for future integration. Do not assume they are active.

## Key Conventions

- **Strict analyzer:** `implicit-casts: false`, `implicit-dynamic: false`, `missing_required_param: error`, `missing_return: error`.
- **Lint rules:** `prefer_single_quotes`, `require_trailing_commas`, `avoid_print`, `use_key_in_widget_constructors`, `prefer_const_constructors`, `avoid_relative_lib_imports`.
- **Entities** use `Equatable` (not Freezed). Located in `shared/domain/entities/entities.dart` and feature-local `domain/entities/` folders.
- **Error handling** uses `dartz` `Either` type in borrow and notifications domain/data layers.
- **Icons:** Lucide (`lucide_icons_flutter`), not Material Icons for UI.
- **Typography:** Google Fonts — Poppins (headings), Inter (body), Merriweather (reader). Defined in `AppTypography`.
- **Assets:** declared in `pubspec.yaml` — `assets/images/`, `icons/`, `animations/`, `samples/pdfs/`, `samples/audio/`.

## Testing

- Single test file: `test/widget_test.dart`. Tests `LoginScreen` inside `ProviderScope` with mocked `SharedPreferences`.
- Tests require `SharedPreferences.setMockInitialValues({})` in `setUpAll` — `main.dart` calls `SharedPreferences.getInstance()` at startup.
- Flutter test framework only — no additional test packages configured.

## Platform Notes

- **SDK:** Dart `^3.10.7` (Flutter 3.10+).
- **Portrait-only:** App locks to portrait orientation (`main.dart`).
- **Edge-to-edge:** System UI set to edge-to-edge transparent mode.
