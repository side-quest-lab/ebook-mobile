import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:e_book_library/features/auth/presentation/screens/splash_screen.dart';
import 'package:e_book_library/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:e_book_library/features/auth/presentation/screens/login_screen.dart';
import 'package:e_book_library/features/auth/presentation/screens/register_screen.dart';
import 'package:e_book_library/features/auth/presentation/screens/interest_selection_screen.dart';
import 'package:e_book_library/features/home/presentation/screens/main_shell.dart';
import 'package:e_book_library/features/search/presentation/screens/search_screen.dart';
import 'package:e_book_library/features/books/presentation/screens/book_detail_screen.dart';
import 'package:e_book_library/features/books/presentation/screens/listen_book_screen.dart';
import 'package:e_book_library/features/reader/presentation/screens/pdf_reader_screen.dart';
import 'package:e_book_library/features/borrow/presentation/screens/borrow_history_screen.dart';
import 'package:e_book_library/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:e_book_library/features/books/presentation/screens/see_all_screen.dart';
import 'package:e_book_library/shared/data/models/mock_data.dart';

part 'app_router.g.dart';

/// Route path constants
abstract class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String interests = '/interests';
  static const String home = '/home';
  static const String search = '/search';
  static const String bookDetail = '/books/:id';
  static const String bookSummary = '/books/:id/summary';
  static const String scanner = '/scanner';
  static const String reader = '/reader/:id';
  static const String audio = '/audio/:id';
  static const String settings = '/settings';
  static const String notifications = '/notifications';
  static const String borrowHistory = '/borrows';
  static const String seeAll = '/see-all/:collectionId';
}

@riverpod
GoRouter router(Ref ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    routes: [
      // Splash
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),

      // Onboarding
      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),

      // Login
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),

      // Register
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // Interest selection
      GoRoute(
        path: AppRoutes.interests,
        name: 'interests',
        builder: (context, state) => const InterestSelectionScreen(),
      ),

      // Main app (with bottom nav)
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        builder: (context, state) => const MainShell(),
      ),

      // Search
      GoRoute(
        path: AppRoutes.search,
        name: 'search',
        builder: (context, state) => const SearchScreen(),
      ),

      // Book detail
      GoRoute(
        path: AppRoutes.bookDetail,
        name: 'bookDetail',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          // Find book from all mock data sources including QR books
          final book = MockData.allBooks
              .followedBy(MockData.continueReading)
              .firstWhere(
                (b) => b.id == id,
                orElse: () => MockData.featuredBooks.first,
              );
          return BookDetailScreen(book: book);
        },
      ),

      // PDF Reader
      GoRoute(
        path: AppRoutes.reader,
        name: 'reader',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          // Find book from mock data
          final book =
              [
                ...MockData.featuredBooks,
                ...MockData.trendingBooks,
                ...MockData.continueReading,
              ].firstWhere(
                (b) => b.id == id,
                orElse: () => MockData.featuredBooks.first,
              );
          // In a real app, pdfUrl would come from the API
          final pdfUrl = state.uri.queryParameters['pdfUrl'];
          return PDFReaderScreen(book: book, pdfUrl: pdfUrl);
        },
      ),

      // Audio Book Player
      GoRoute(
        path: AppRoutes.audio,
        name: 'audio',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          // Find book from mock data
          final book =
              [
                ...MockData.featuredBooks,
                ...MockData.trendingBooks,
                ...MockData.continueReading,
              ].firstWhere(
                (b) => b.id == id,
                orElse: () => MockData.featuredBooks.first,
              );
          // Use Atomic Habits chapters as default, in a real app these would come from the API
          const chapters = MockData.atomicHabitsChapters;
          return ListenBookScreen(book: book, chapters: chapters);
        },
      ),

      // Notifications
      GoRoute(
        path: AppRoutes.notifications,
        name: 'notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),

      // Borrow History
      GoRoute(
        path: AppRoutes.borrowHistory,
        name: 'borrowHistory',
        builder: (context, state) => const BorrowHistoryScreen(),
      ),

      // See All
      GoRoute(
        path: AppRoutes.seeAll,
        name: 'seeAll',
        builder: (context, state) {
          final collectionId = state.pathParameters['collectionId']!;
          final title = state.uri.queryParameters['title'] ?? 'All Books';
          return SeeAllScreen(title: title, collectionId: collectionId);
        },
      ),
    ],

    // Error page
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Page not found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(state.error?.toString() ?? 'Unknown error'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(AppRoutes.home),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
}
