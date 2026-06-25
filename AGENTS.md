# AGENTS.md — E-Book Library Mobile (Flutter)

Compact orientation for OpenCode sessions. Read this before touching `lib/`.

## Quick facts

- **App**: Flutter 3.10+ / Dart 3.10+ mobile client for the E-Library backend.
- **Layout**: `lib/main.dart` (bootstrap) → `lib/app.dart` (`MaterialApp.router` + auth-driven redirect) → `lib/main_shell.dart` (bottom-nav scaffold).
- **Per-feature structure**: `lib/features/<name>/{data,domain,presentation}`. Shared infra lives in `lib/core/` (network, router, storage, theme, constants) and `lib/shared/` (api_providers, reusable widgets).
- **No sub-packages / monorepo**: single Flutter app, no Melos/workspace.

## Setup & dev loop

```bash
flutter pub get
flutter run                                          # default env (dev, Android emulator baseUrl)
flutter run --dart-define=ENV=ios-dev                # iOS simulator
flutter run --dart-define=ENV=staging
flutter run --dart-define=API_BASE_URL=http://x:8000 # ad-hoc override, beats app_config.json
```

- Port orientation locked to portrait, transparent system bars (set in `main.dart`).
- Per-developer secrets/secrets-URLs go in `assets/config/app_config.local.json` (gitignored). The loader merges it on top of the env block selected via `--dart-define=ENV=...` (`dev` | `ios-dev` | `staging` | `prod`).
- `MOBILE_TASKS.md` lists the in-flight roadmap by phase (P0–Pn). Check it before assuming a feature is missing.

## Verify before commit

Run in this order — analyzer is strict and slow on refactors:

```bash
dart run build_runner build --delete-conflicting-outputs   # only if you touched codegen sources (see below)
dart fix --apply
flutter analyze
flutter test
```

`flutter test test/path/to/file_test.dart` runs a single file. `flutter test --coverage` + `genhtml coverage/lcov.info -o coverage/html` for LCOV.

## Architecture patterns (do not deviate)

- **State**: `flutter_riverpod` 3.x. Use plain `Provider` / `FutureProvider` / `StreamProvider` / `NotifierProvider`. Do **not** import `riverpod_annotation` or use `@riverpod` codegen — the codebase is hand-written, even though the package is in dev_dependencies.
- **DI**: every repo reads `ref.watch(dioClientProvider)` from `lib/shared/data/api/api_providers.dart`. `appConfigProvider` is intentionally `throw UnimplementedError` and **must** be overridden in `ProviderScope` (see `main.dart:27-32` and `test/widget_test.dart:23-26`).
- **Long-lived providers**: audio player uses `NotifierProvider` (no `autoDispose`) so playback survives tab switches.
- **Networking**: every request goes through `DioClient.send<T>(perform, parseData: …)` which returns an `ApiEnvelope<T>`. The backend always responds HTTP 200 with `{status:{code, message}, data, meta?}` — `parse` throws `ApiFailure` when `status.code != 'SUCCESS'`. Do not call `dio.raw` directly from repos.
- **Auth refresh**: `AuthInterceptor` auto-refreshes on `status.code == 'UNAUTHORIZED'` (skips the `/api/auth/{login,register,refresh,logout}` endpoints) and clears tokens on refresh failure. Repos don't need to handle 401s.
- **Storage**: `HiveInit.bootstrap()` opens all boxes in `main()` before `runApp`; use the typed getters on `HiveInit` (e.g. `HiveInit.books`, `HiveInit.userProfile`). Tokens live in `flutter_secure_storage` via `SecureTokenStore` — never write tokens to Hive.
- **Cache pattern**: cache-first read with TTL (`AppConstants.listCacheTtl = 5m`, `detailCacheTtl = 10m`), then provider invalidates the relevant box after a mutation. Mirror this when adding endpoints.
- **Routing**: register new routes in `lib/core/router/app_routes.dart` (constants) and wire them in `app_router.dart`. Screens that should be tabs live under the `MainShellRoute` branch.
- **New feature checklist**: create `lib/features/<name>/{data,domain,presentation}` with `data/<name>_repository_impl.dart`, `domain/<name>_repository.dart` (+ `entities/`), `presentation/providers/` + `screens/`. Wire the provider in `app_router.dart` and add a test in `test/<name>/`.

## Testing conventions

- `package:mocktail` (not mockito) for stubs. Register fallback values in `setUpAll` (see `test/auth/auth_repository_test.dart:62`).
- Stub Dio by implementing a private `_Adapter implements HttpClientAdapter` that returns a `ResponseBody.fromBytes` with a hand-built envelope — never call the real backend in tests. Use the `_envelope(data, code: 'SUCCESS', message: 'ok')` helper shape.
- Widget tests must call `SharedPreferences.setMockInitialValues({})` and override `appConfigProvider` with a real `AppConfig(env: AppEnv.dev, apiBaseUrl: 'http://localhost:8000', presignedHostAllowlist: [...])`.
- Mocks are hand-written (`class _MockX extends Mock implements X`); the project does not run mock codegen.

## Lint gotchas (block CI)

`analysis_options.yaml` extends `flutter_lints` and enforces:

- `analyzer.strong-mode: implicit-casts: false`, `implicit-dynamic: false` — annotate everything, no inferred dynamic.
- `require_trailing_commas`, `prefer_single_quotes`, `prefer_const_constructors`, `use_key_in_widget_constructors`, `sized_box_for_whitespace`, `use_colored_box`, `prefer_if_elements_to_conditional_expressions`.
- `missing_required_param: error`, `missing_return: error`, `dead_code: warning` — these are not style nits.
- `**/*.g.dart` and `**/*.freezed.dart` are excluded from analysis. Keep that in mind when you do add codegen sources.

If you ever do flip on codegen, regenerate with `dart run build_runner build --delete-conflicting-outputs` (also see `dart-collect-coverage` and `dart-fix-static-analysis-errors` skills).

## MCP / opencode config

- `opencode.json` enables `dart-mcp-server` (`dart mcp-server`) and `mobile-mcp` (`npx @mobilenext/mobile-mcp@latest`) — prefer these over raw `flutter run` when you need a live app to inspect or drive.
- Local skills live in `.agents/skills/` (Flutter- and Dart-specific). The general Flutter/Dart ruleset is at `.agents/rules/flutter_dart.md` — read it once before refactoring.

## Pointers to other docs

- `README.md` — phase table, tech stack, structure tree.
- `DESIGN.md` — design tokens (coral `#cc785c`, canvas `#faf9f5`, ink `#141413`, Geist font). Never hardcode colors/sizes — pull from `lib/core/theme/`.
- `MOBILE_TASKS.md` — the prioritized work queue (wire-format fixes, unread-count, borrow detail, OAuth, FCM, etc.). Tasks cite exact files.
- Backend wire-format mismatches are tracked in `BACKEND_GAPS.md` / `API_COVERAGE.md` (sibling docs in the repo root — read before touching parsers).
