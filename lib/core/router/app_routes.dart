class AppRoutes {
  AppRoutes._();

  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static String resetPasswordWithToken(String token) =>
      '/reset-password?token=$token';
  static const String changePassword = '/change-password';
  static const String verifyEmail = '/verify-email';
  static String verifyEmailWithToken(String token) =>
      '/verify-email?token=$token';

  static const String home = '/';
  static const String library = '/library';
  static const String scanner = '/scanner';
  static const String stats = '/stats';
  static const String profile = '/profile';

  static String bookDetail(String id) => '/book/$id';
  static const String bookDetailPattern = '/book/:id';
  static String bookReviews(String id) => '/book/$id/reviews';
  static const String bookReviewsPattern = '/book/:id/reviews';

  static String category(String id) => '/category/$id';
  static const String categoryPattern = '/category/:id';
  static const String search = '/search';
  static String seeAll(String section) => '/see-all/$section';
  static const String seeAllPattern = '/see-all/:section';

  static const String editProfile = '/profile/edit';
  static const String favoriteGenres = '/profile/genres';
  static const String notificationPreferences = '/profile/notifications';
  static const String continueReading = '/library/continue';
  static const String borrowHistory = '/borrow/history';
  static const String borrowLimits = '/borrow/limits';
  static String borrowDetail(String id) => '/borrow/$id';
  static const String borrowDetailPattern = '/borrow/:id';
  static const String notifications = '/notifications';
  static String pdfReader(String bookId) => '/reader/pdf/$bookId';
  static const String pdfReaderPattern = '/reader/pdf/:bookId';
  static String audioPlayer(String bookId) => '/audio/$bookId';
  static const String audioPlayerPattern = '/audio/:bookId';
  static const String achievements = '/achievements';
  static const String goals = '/goals';
}
