# AGENTS.md

Compact guide for agents working in this repo. Read `PLAN.md` for the build roadmap, `API_COVERAGE.md` for backend/frontend gaps, and `DESIGN.md` for the design system.

## Architecture

- **Flutter 3.10+ / Dart 3.10+** app named `e_book_library`.
- **Layered per feature**: `lib/features/<feature>/{data,domain,presentation}` — `data` holds `*_api.dart` + `*_repository_impl.dart`, `domain` holds abstract repositories + entities, `presentation` holds providers + screens.
- **Shared**: `lib/core/` (network, router, theme, storage, constants), `lib/shared/` (data cache, widgets, API providers).
- **State**: Riverpod 3.x (`flutter_riverpod`). Hand-rolled providers — no `@riverpod` codegen despite `riverpod_annotation` being in `pubspec.yaml`.
- **Routing**: GoRouter in `lib/core/router/app_router.dart`. Routes are constants in `lib/core/router/app_routes.dart`.
- **Cache**: Hive boxes opened in `lib/core/storage/hive_boxes.dart`, accessed via `HiveInit.*` getters.

## Critical gotchas

### Backend JSON is camelCase, not snake_case

`BACKEND_PLAN.md` shows the DB schema in snake_case, but Spring's default Jackson serialization sends **camelCase** to the client. Mobile `fromJson` parsers must use camelCase keys. See `API_COVERAGE.md` for the full list of mismatches.

Existing entities already use the correct camelCase keys (`accessToken`, `firstName`, `coverUrl`, etc.). When adding new fields, **check what the backend actually returns**, don't trust the DB column name.

Known request-body mismatches to fix before they cause silent failures:
- `ProfileApi.updateProfile` sends `first_name`/`last_name`/`favorite_genres` — backend expects `firstName`/`lastName`/`favoriteGenres`.
- `LibraryApi.addToLibrary` / `removeFromLibrary` send `shelf_type` — backend expects `shelfType`.

### Riverpod 3.x API quirks

- `StateProvider` is **not exported** from `flutter_riverpod` 3.3.2. Use `NotifierProvider<Notifier<T>, T>` with a `Notifier<T>` subclass.
- `FutureProvider.family` is a **builder call, not a type**. Don't annotate the variable: write `final foo = FutureProvider.family<T, Arg>((ref, arg) async { ... })` without a type annotation.
- `StateNotifierProvider` and similar legacy providers are in `lib/riverpod.dart` internals — don't import them directly.

### Hand-rolled JSON, no codegen

Despite `json_serializable`, `freezed`, and `riverpod_generator` being dev dependencies, this project uses hand-rolled `fromJson`/`toJson` and manual providers. Don't run `build_runner` unless explicitly asked — it will generate unused `.g.dart`/`.freezed.dart` files.

### Runtime config

API base URL is loaded at startup from `assets/config/app_config.json`, keyed by `ENV` from `--dart-define=ENV=...`. Available envs: `dev` (Android emulator → `10.0.2.2:8000`), `ios-dev`, `staging`, `prod`. Per-developer overrides go in `assets/config/app_config.local.json` (gitignored) or via `--dart-define=API_BASE_URL=...`.

`appConfigProvider` in `lib/shared/data/api/api_providers.dart` **must be overridden** in `main.dart` with the loaded `AppConfig`.

### Code style (enforced by lints)

- No comments in code.
- Single quotes, trailing commas.
- Absolute imports only (`package:e_book_library/...`) — `avoid_relative_lib_imports` is enabled.
- `prefer_const_constructors` is aggressive; `dart fix --apply` handles most cases.

## Commands

```bash
flutter pub get
flutter analyze          # must be clean before commit
flutter test             # 6/6 baseline; run after changes
dart fix --apply         # auto-fix const/prefer_const issues
```

For a focused verification: `flutter analyze lib/features/<feature>/` then `flutter test test/path/to/specific_test.dart`.

## Phase status

See `PLAN.md` for the full roadmap. Current state (commits on `develop`):
- ✅ Phase 1 (Foundation), Phase 2 (Auth), Phase 3 (Books), Phase 4 (Profile & Library)
- ⏳ Phase 5 (Borrow), Phase 6 (Notifications), Phase 7 (Stats), Phase 8 (File Delivery), Phase 9 (Polish)

## Skills (local, in `.agents/skills/`)

Load via the `skill` tool when a task matches. Relevant ones for typical work:
- `dart-add-unit-test`, `flutter-add-widget-test` — tests
- `dart-run-static-analysis`, `dart-fix-static-analysis-errors` — lint workflows
- `flutter-fix-layout-issues` — overflow/render errors
- `flutter-apply-architecture-best-practices` — when unsure about layering
