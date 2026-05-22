/// Core constants for the E-Book Library app
library;

import 'dart:io' show Platform;

/// App-wide constants
class AppConstants {
  AppConstants._();

  static const String appName = 'E-Book Library';
  static const String appVersion = '1.0.0';

  static const Duration searchDebounce = Duration(milliseconds: 400);
  static const Duration scrollThrottle = Duration(milliseconds: 100);

  static const int maxBooksPerPage = 20;
  static const int maxSearchHistory = 10;
  static const int maxRecentBooks = 5;
}

class StorageKeys {
  StorageKeys._();

  static const String onboardingComplete = 'onboarding_complete';
  static const String themeMode = 'theme_mode';
  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
  static const String userId = 'user_id';
  static const String userPreferences = 'user_preferences';
  static const String searchHistory = 'search_history';
  static const String downloadedBooks = 'downloaded_books';
  static const String readingProgress = 'reading_progress';
  static const String audioProgress = 'audio_progress';
  static const String accessTokenExpiresAt = 'access_token_expires_at';
  static const String refreshTokenExpiresAt = 'refresh_token_expires_at';
}

class ApiConstants {
  ApiConstants._();

  /// Android emulator uses 10.0.2.2 to reach host localhost.
  static String get baseUrl => Platform.isAndroid
      ? 'http://10.0.2.2:8000/api'
      : 'http://localhost:8000/api';

  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String refreshToken = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';

  // Books
  static const String books = '/books';
  static const String bookDetail = '/books/{id}';
  static const String bookSummary = '/books/{id}/summary';

  // User
  static const String profile = '/users/profile';
  static const String borrowHistory = '/users/borrows';
  static const String readingStats = '/users/stats';
}
