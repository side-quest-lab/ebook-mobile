# E-Library Mobile App

> Modern mobile application for the E-Library Management System built with Flutter

## Status: All 9 Phases Complete ✅

| Phase | Feature                                             | Status |
| ----- | --------------------------------------------------- | ------ |
| 1     | Foundation (theme, routing, network, storage)       | ✅     |
| 2     | Auth (login, register, session restore)             | ✅     |
| 3     | Books (catalog, search, detail, reviews)            | ✅     |
| 4     | Profile & Library (shelves, continue reading)       | ✅     |
| 5     | Borrow (history, limits, QR scan, renew/return)     | ✅     |
| 6     | Notifications (bell badge, filter, slidable)        | ✅     |
| 7     | Stats (period chart, achievements, goals)           | ✅     |
| 8     | File Delivery (PDF reader, audiobook + mini-player) | ✅     |
| 9     | Polish (animations, empty/error states, docs)       | ✅     |

## Tech Stack

| Layer            | Technology                                             |
| ---------------- | ------------------------------------------------------ |
| Framework        | Flutter 3.10+                                          |
| Language         | Dart 3.10+                                             |
| State Management | Riverpod 3.x (flutter_riverpod)                        |
| Navigation       | GoRouter                                               |
| Networking       | Dio                                                    |
| Local Storage    | Hive (cache) + flutter_secure_storage (tokens)         |
| Charts           | fl_chart                                               |
| PDF              | flutter_pdfview                                        |
| Audio            | just_audio                                             |
| Scanner          | mobile_scanner                                         |
| Animations       | flutter_animate, flutter_staggered_animations, shimmer |
| Lottie           | lottie (asset hooks ready)                             |

## Prerequisites

- Flutter SDK 3.10+
- Android Studio (for Android development)
- Xcode (for iOS development, macOS only)

```bash
flutter doctor
```

## Setup

```bash
flutter pub get
flutter run
```

The app reads `assets/config/app_config.json` for the API base URL. Select the env via `--dart-define=ENV=dev` (default), `ios-dev`, `staging`, or `prod`. Per-developer overrides go in `assets/config/app_config.local.json` (gitignored).

## Commands

| Command             | Description                |
| ------------------- | -------------------------- |
| `flutter run`       | Run app in debug mode      |
| `flutter test`      | Run all tests              |
| `flutter analyze`   | Run static analysis        |
| `dart fix --apply`  | Auto-fix const/lint issues |
| `flutter build apk` | Build Android APK          |

## Project Structure

```
lib/
├── main.dart                              # App entry point
├── app.dart                               # MaterialApp.router
├── main_shell.dart                        # Bottom-nav scaffold
├── config/                                # AppConfig, AppEnv
├── core/
│   ├── constants/                         # AppConstants, StorageKeys, ApiConstants
│   ├── network/                           # DioClient, AuthInterceptor, ApiEnvelope, ApiError, Paged
│   ├── router/                            # GoRouter, AppRoutes, MainShellRoute
│   ├── storage/                           # HiveInit, HiveBoxes, SecureTokenStore
│   └── theme/                             # AppColors, AppTypography, AppSpacing, AppRadii, AppTheme
├── shared/
│   ├── data/                              # api_providers, cache_service
│   └── presentation/widgets/              # AppButton, BookCard, ShimmerLoading, Avatar, etc.
└── features/
    ├── auth/                              # Login, register, splash, session restore
    ├── home/                              # Home tab (banners, categories, featured, trending)
    ├── books/                             # Book detail, search, see-all, reviews
    ├── library/                           # Shelves (reading/finished/want/favorites), continue reading
    ├── profile/                           # Profile, edit, favorite genres
    ├── borrow/                            # History, limits, scanner, confirm sheet
    ├── notifications/                     # List, filter, slidable delete, bell badge
    ├── stats/                             # Period chart, achievements, goals
    └── reader/                            # PDF reader, audio player, mini player
```

## Design System

- **Primary:** `#cc785c` (coral/terracotta)
- **Canvas:** `#faf9f5` (warm cream)
- **Ink:** `#141413` (near-black)
- **Fonts:** Geist (body), GeistMono (mono) — local TTFs in `assets/fonts/`
- All tokens centralized in `core/theme/` — never hardcode values
- WCAG AA accessibility

## Backend Integration

- Base URL: `http://10.0.2.2:8000` (Android emulator) / `http://localhost:8000` (iOS sim)
- All endpoints documented in `BACKEND_PLAN.md` and tracked in `API_COVERAGE.md`
- Mobile-vs-backend mismatches tracked in `BACKEND_GAPS.md`
- Auth: JWT access + refresh tokens, refresh-on-`UNAUTHORIZED` via Dio interceptor
- Errors: backend returns HTTP 200 with `status.code` in body — interceptor reads it

## Architecture Patterns

- **Layered per feature:** `data` (api + repository impl), `domain` (abstract repo + entities), `presentation` (providers + screens)
- **Cache-first with background refresh:** Hive boxes per feature, TTL-based expiry
- **Optimistic mutations:** provider invalidates relevant cache after write
- **Long-lived providers:** audio player survives tab switches via `NotifierProvider` (not autoDispose)

## See Also

- `AGENTS.md` — Guide for AI agents working in this repo
