/// Core constants for the E-Book Library app
library;

/// App-wide constants
class AppConstants {
  AppConstants._();

  static const String appName = 'E-Book Library';
  static const String appVersion = '1.0.0';

  // Animation durations
  static const Duration animFast = Duration(milliseconds: 150);
  static const Duration animNormal = Duration(milliseconds: 300);
  static const Duration animSlow = Duration(milliseconds: 450);
  static const Duration animVerySlow = Duration(milliseconds: 600);

  // Page transition duration
  static const Duration pageTransition = Duration(milliseconds: 350);

  // Debounce & throttle
  static const Duration searchDebounce = Duration(milliseconds: 400);
  static const Duration scrollThrottle = Duration(milliseconds: 100);

  // Limits
  static const int maxBooksPerPage = 20;
  static const int maxSearchHistory = 10;
  static const int maxRecentBooks = 5;
}

/// Storage keys for local persistence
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
}

/// API endpoints (will be used later)
class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://api.elibrary.com/v1';

  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String refreshToken = '/auth/refresh';
  static const String logout = '/auth/logout';

  // Books
  static const String books = '/books';
  static const String bookDetail = '/books/{id}';
  static const String bookSummary = '/books/{id}/summary';

  // User
  static const String profile = '/users/profile';
  static const String borrowHistory = '/users/borrows';
  static const String readingStats = '/users/stats';
}
