class ApiConstants {
  ApiConstants._();

  static const String auth = '/api/auth';
  static const String login = '/api/auth/login';
  static const String register = '/api/auth/register';
  static const String refresh = '/api/auth/refresh';
  static const String logout = '/api/auth/logout';
  static const String me = '/api/auth/me';
  static const String forgotPassword = '/api/auth/forgot-password';
  static const String resetPassword = '/api/auth/reset-password';
  static const String changePassword = '/api/auth/change-password';
  static const String verifyEmail = '/api/auth/verify-email';
  static const String resendVerification = '/api/auth/resend-verification';

  static const String books = '/api/books';
  static const String featuredBooks = '/api/books/featured';
  static const String trendingBooks = '/api/books/trending';
  static const String searchBooks = '/api/books/search';
  static const String searchSuggestions = '/api/books/search/suggestions';
  static const String scanBook = '/api/books/scan';
  static String bookById(String id) => '/api/books/$id';
  static String similarBooks(String id) => '/api/books/$id/similar';
  static String bookReviews(String id) => '/api/books/$id/reviews';
  static String bookPdf(String id) => '/api/books/$id/pdf';
  static String bookChapters(String id) => '/api/books/$id/chapters';
  static String bookAudio(String id, String chapterId) =>
      '/api/books/$id/audio/$chapterId';
  static String bookReview(String id) => '/api/books/$id/reviews';

  static const String categories = '/api/categories';
  static const String banners = '/api/banners';

  static const String users = '/api/users';
  static const String userProfile = '/api/users/profile';
  static const String userDevices = '/api/users/devices';
  static const String notificationPreferences = '/api/users/notification-preferences';
  static String userDeviceById(String id) => '/api/users/devices/$id';
  static const String userLibrary = '/api/users/library';
  static String userLibraryItem(String bookId) => '/api/users/library/$bookId';
  static const String continueReading = '/api/users/continue-reading';
  static const String readingProgress = '/api/users/reading-progress';
  static const String readingStats = '/api/users/stats';
  static const String achievements = '/api/users/achievements';
  static const String goals = '/api/users/goals';
  static String goalById(String id) => '/api/users/goals/$id';

  static const String borrows = '/api/borrows';
  static String borrowById(String id) => '/api/borrows/$id';
  static const String borrowLimits = '/api/borrows/limits';
  static const String activeBorrows = '/api/borrows/active';
  static String borrowReturn(String id) => '/api/borrows/$id/return';
  static String borrowRenew(String id) => '/api/borrows/$id/renew';

  static const String notifications = '/api/notifications';
  static const String unreadNotifications = '/api/notifications/unread-count';
  static String notificationRead(String id) => '/api/notifications/$id/read';
  static const String readAllNotifications = '/api/notifications/read-all';
  static String notificationDelete(String id) => '/api/notifications/$id';
}
