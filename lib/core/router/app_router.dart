import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/domain/entities/auth_state.dart';
import '../../features/auth/presentation/screens/change_password_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/verify_email_screen.dart';
import '../../features/borrow/domain/entities/scan_result.dart';
import '../../features/borrow/presentation/screens/borrow_detail_screen.dart';
import '../../features/borrow/presentation/screens/borrow_history_screen.dart';
import '../../features/borrow/presentation/screens/borrow_limits_screen.dart';
import '../../features/borrow/presentation/screens/scan_result_screen.dart';
import '../../features/borrow/presentation/screens/scanner_screen.dart';
import '../../features/books/presentation/screens/book_detail_screen.dart';
import '../../features/books/presentation/screens/book_reviews_screen.dart';
import '../../features/books/presentation/screens/category_books_screen.dart';
import '../../features/books/presentation/screens/search_screen.dart';
import '../../features/books/presentation/screens/see_all_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/library/presentation/screens/continue_reading_screen.dart';
import '../../features/library/presentation/screens/library_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/profile/presentation/screens/favorite_genres_screen.dart';
import '../../features/profile/presentation/screens/notification_preferences_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/reader/presentation/screens/audio_player_screen.dart';
import '../../features/reader/presentation/screens/pdf_reader_screen.dart';
import '../../features/stats/presentation/screens/achievements_screen.dart';
import '../../features/stats/presentation/screens/goals_screen.dart';
import '../../features/stats/presentation/screens/stats_screen.dart';
import '../../main_shell.dart';
import 'app_routes.dart';
import 'main_shell_route.dart';

class AppRouter {
  AppRouter._();

  static GoRouter build({required ValueListenable<AuthState> authListenable}) {
    return GoRouter(
      initialLocation: AppRoutes.splash,
      refreshListenable: authListenable,
      redirect: (BuildContext context, GoRouterState state) {
        final AuthState auth = authListenable.value;
        final String location = state.matchedLocation;
        final bool atSplash = location == AppRoutes.splash;
        final bool atAuthScreen =
            location == AppRoutes.login ||
            location == AppRoutes.register ||
            location == AppRoutes.forgotPassword ||
            location.startsWith('${AppRoutes.resetPassword}?');
        final bool authenticated = auth is Authenticated;
        final bool deciding =
            auth is AuthInitial || auth is AuthLoading || (auth is AuthError);

        if (atSplash && !deciding) {
          return authenticated ? AppRoutes.home : AppRoutes.login;
        }
        if (!authenticated && !deciding) {
          return atAuthScreen ? null : AppRoutes.login;
        }
        if (authenticated && atAuthScreen) return AppRoutes.home;
        return null;
      },
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.splash,
          builder: (_, _) => const SplashScreen(),
        ),
        GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginScreen()),
        GoRoute(
          path: AppRoutes.register,
          builder: (_, _) => const RegisterScreen(),
        ),
        GoRoute(
          path: AppRoutes.forgotPassword,
          builder: (_, _) => const ForgotPasswordScreen(),
        ),
        GoRoute(
          path: AppRoutes.resetPassword,
          builder: (_, GoRouterState s) =>
              ResetPasswordScreen(token: s.uri.queryParameters['token']),
        ),
        GoRoute(
          path: AppRoutes.changePassword,
          builder: (_, _) => const ChangePasswordScreen(),
        ),
        GoRoute(
          path: AppRoutes.verifyEmail,
          builder: (_, GoRouterState s) =>
              VerifyEmailScreen(token: s.uri.queryParameters['token']),
        ),
        mainShellRoute(
          builder: (_, _, Widget shell) => shell,
          routes: <RouteBase>[
            GoRoute(
              path: AppRoutes.home,
              builder: (_, _) => const HomeScreen(),
            ),
            GoRoute(
              path: AppRoutes.library,
              builder: (_, _) => const LibraryScreen(),
            ),
            GoRoute(
              path: AppRoutes.scanner,
              builder: (_, _) => const ScannerScreen(),
            ),
            GoRoute(
              path: AppRoutes.stats,
              builder: (_, _) => const StatsScreen(),
            ),
            GoRoute(
              path: AppRoutes.profile,
              builder: (_, _) => const ProfileScreen(),
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.bookDetailPattern,
          builder: (_, GoRouterState s) =>
              BookDetailScreen(bookId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: AppRoutes.bookReviewsPattern,
          builder: (_, GoRouterState s) =>
              BookReviewsScreen(bookId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: AppRoutes.categoryPattern,
          builder: (_, GoRouterState s) =>
              CategoryBooksScreen(categoryId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: AppRoutes.search,
          builder: (_, _) => const SearchScreen(),
        ),
        GoRoute(
          path: AppRoutes.seeAllPattern,
          builder: (_, GoRouterState s) =>
              SeeAllScreen(section: s.pathParameters['section']!),
        ),
        GoRoute(
          path: AppRoutes.editProfile,
          builder: (_, _) => const EditProfileScreen(),
        ),
        GoRoute(
          path: AppRoutes.favoriteGenres,
          builder: (_, _) => const FavoriteGenresScreen(),
        ),
        GoRoute(
          path: AppRoutes.notificationPreferences,
          builder: (_, _) => const NotificationPreferencesScreen(),
        ),
        GoRoute(
          path: AppRoutes.continueReading,
          builder: (_, _) => const ContinueReadingScreen(),
        ),
        GoRoute(
          path: AppRoutes.borrowHistory,
          builder: (_, _) => const BorrowHistoryScreen(),
        ),
        GoRoute(
          path: AppRoutes.borrowLimits,
          builder: (_, _) => const BorrowLimitsScreen(),
        ),
        GoRoute(
          path: AppRoutes.borrowDetailPattern,
          builder: (_, GoRouterState s) =>
              BorrowDetailScreen(borrowId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: AppRoutes.notifications,
          builder: (_, _) => const NotificationsScreen(),
        ),
        GoRoute(
          path: AppRoutes.pdfReaderPattern,
          builder: (_, GoRouterState s) =>
              PdfReaderScreen(bookId: s.pathParameters['bookId']!),
        ),
        GoRoute(
          path: AppRoutes.audioPlayerPattern,
          builder: (_, GoRouterState s) =>
              AudioPlayerScreen(bookId: s.pathParameters['bookId']!),
        ),
        GoRoute(
          path: AppRoutes.achievements,
          builder: (_, _) => const AchievementsScreen(),
        ),
        GoRoute(path: AppRoutes.goals, builder: (_, _) => const GoalsScreen()),
        GoRoute(
          path: '/scan-result',
          builder: (_, GoRouterState s) {
            final Object? extra = s.extra;
            if (extra is ScanResult) {
              return ScanResultScreen(result: extra);
            }
            return const ScanResultScreen(
              result: ScanResult(
                bookId: '',
                bookTitle: '',
                bookAuthor: '',
                copyId: '',
                copyCode: '',
                format: '',
                status: '',
              ),
            );
          },
        ),
      ],
    );
  }

  static Widget placeholder(Widget child) => MainShell(child: child);
}

class AuthListenable extends ChangeNotifier
    implements ValueListenable<AuthState> {
  AuthListenable(AuthState initial) : _value = initial;

  AuthState _value;

  @override
  AuthState get value => _value;

  void update(AuthState next) {
    if (next == _value) return;
    _value = next;
    notifyListeners();
  }
}
