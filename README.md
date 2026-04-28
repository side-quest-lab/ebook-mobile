# E-Library Mobile App

> Modern mobile application for the E-Library Management System built with Flutter

## Tech Stack

| Layer            | Technology                  |
| ---------------- | --------------------------- |
| Framework        | Flutter 3.10+               |
| Language         | Dart 3.10+                  |
| State Management | Riverpod (flutter_riverpod) |
| Navigation       | GoRouter                    |
| Networking       | Dio + Retrofit              |
| Local Storage    | Hive + SharedPreferences    |
| Auth             | Firebase Auth               |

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

## Commands

| Command             | Description           |
| ------------------- | --------------------- |
| `flutter run`       | Run app in debug mode |
| `flutter test`      | Run all tests         |
| `flutter analyze`   | Run static analysis   |
| `flutter build apk` | Build Android APK     |

## Project Structure

```
lib/
├── main.dart                        # App entry point
├── app.dart                         # MaterialApp config, theme provider (@riverpod)
├── main_shell.dart                  # Bottom navigation shell (wraps all tabs)
├── core/
│   ├── animations/                  # Animation constants (AppAnimations)
│   ├── constants/                   # App-wide constants (AppConstants, StorageKeys, ApiConstants)
│   ├── router/                      # GoRouter config (AppRoutes)
│   └── theme/                       # Design system (AppColors, AppTypography, AppSpacing, AppTheme)
├── features/
│   ├── auth/                        # Splash, onboarding, login, register, interest selection
│   ├── home/                        # Home tab (banner carousel, book sections, categories)
│   ├── books/                       # Book detail, PDF reader, audiobook player, see-all
│   ├── library/                     # Library browsing with categories
│   ├── search/                      # Book search
│   ├── borrow/                      # Borrow history, confirmation dialogs
│   ├── notifications/               # Notification list with filters
│   ├── profile/                     # User profile, settings, sign-out
│   ├── reader/                      # PDF reader screen
│   ├── scanner/                     # QR code scanner
│   └── stats/                       # Reading statistics
└── shared/
    ├── data/models/                 # Mock data for development
    ├── domain/entities/             # Core entities (Book, User, Category, etc.)
    └── presentation/widgets/        # Reusable widgets (AppButton, BookCard, ShimmerLoading, etc.)
```

## Design System

- Primary: `#00BC7D` (Green MaterialColor swatch)
- Accent: `#F5A623` (Warm amber)
- Fonts: Inter (body), Poppins (headings), Merriweather (reader)
- All tokens centralized in `core/theme/` — never hardcode values
- WCAG AA accessibility
