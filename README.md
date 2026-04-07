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
# Verify Flutter installation
flutter doctor
```

## Setup

1. Install dependencies:

```bash
flutter pub get
```

2. Run on device/emulator:

```bash
flutter run
```

## Commands

| Command             | Description           |
| ------------------- | --------------------- |
| `flutter run`       | Run app in debug mode |
| `flutter test`      | Run all tests         |
| `flutter build apk` | Build Android APK     |
| `flutter analyze`   | Run static analysis   |

## Project Structure

```
mobile/
├── lib/
│   ├── core/           # Core functionality
│   ├── features/       # Feature modules (auth, home, books, etc.)
│   ├── shared/         # Shared widgets and models
│   ├── app.dart
│   └── main.dart
├── assets/             # Images, icons, fonts
├── test/               # Tests
└── pubspec.yaml        # Dependencies
```

## Design System

- Primary: `#00522C` (Dark green)
- Accent: `#F5A623` (Warm amber)
- Fonts: Inter, Poppins, Merriweather
- WCAG AA accessibility
