import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:e_book_library/features/auth/presentation/screens/splash_screen.dart';
import 'package:e_book_library/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:e_book_library/features/auth/presentation/screens/login_screen.dart';
import 'package:e_book_library/features/auth/presentation/screens/register_screen.dart';
import 'package:e_book_library/features/auth/presentation/screens/interest_selection_screen.dart';
import 'package:e_book_library/features/auth/presentation/providers/auth_providers.dart';
import 'package:e_book_library/features/auth/domain/auth_state.dart';
import 'package:e_book_library/main_shell.dart';
import 'package:e_book_library/features/search/presentation/screens/search_screen.dart';
import 'package:e_book_library/features/books/presentation/screens/book_detail_screen.dart';
import 'package:e_book_library/features/books/presentation/screens/listen_book_screen.dart';
import 'package:e_book_library/features/reader/presentation/screens/pdf_reader_screen.dart';
import 'package:e_book_library/features/borrow/presentation/screens/borrow_history_screen.dart';
import 'package:e_book_library/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:e_book_library/features/books/presentation/screens/see_all_screen.dart';
import 'package:e_book_library/shared/data/models/mock_data.dart';
import 'package:e_book_library/features/books/presentation/providers/books_providers.dart';

part 'app_router.g.dart';

abstract class AppRoutes {
  static const String home = '/';
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String interests = '/interests';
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
  final authAsync = ref.watch(authProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      if (state.matchedLocation == AppRoutes.splash) return null;

      if (authAsync.isLoading) return null;

      final isAuthenticated = authAsync.when(
        data: (state) => state.status == AuthStatus.authenticated,
        loading: () => false,
        error: (err, st) => false,
      );
      final isAuthRoute = [
        AppRoutes.onboarding,
        AppRoutes.login,
        AppRoutes.register,
        AppRoutes.interests,
      ].contains(state.matchedLocation);

      if (isAuthenticated && isAuthRoute) return AppRoutes.home;
      if (!isAuthenticated && !isAuthRoute) return AppRoutes.login;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),

      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),

      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),

      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),

      GoRoute(
        path: AppRoutes.interests,
        name: 'interests',
        builder: (context, state) => const InterestSelectionScreen(),
      ),

      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        builder: (context, state) => const MainShell(),
      ),

      GoRoute(
        path: AppRoutes.search,
        name: 'search',
        builder: (context, state) => const SearchScreen(),
      ),

      GoRoute(
        path: AppRoutes.bookDetail,
        name: 'bookDetail',
        builder: (context, state) {
          final id = state.pathParameters['id']!;

          final bookAsync = ref.read(bookDetailProvider(id));

          final book = bookAsync.when(
            data: (b) => b,
            loading: () => MockData.allBooks
                .followedBy(MockData.continueReading)
                .firstWhere(
                  (b) => b.id == id,
                  orElse: () => MockData.featuredBooks.first,
                ),
            error: (_, __) => MockData.allBooks
                .followedBy(MockData.continueReading)
                .firstWhere(
                  (b) => b.id == id,
                  orElse: () => MockData.featuredBooks.first,
                ),
          );
          return BookDetailScreen(book: book);
        },
      ),

      GoRoute(
        path: AppRoutes.reader,
        name: 'reader',
        builder: (context, state) {
          final id = state.pathParameters['id']!;

          final book =
              [
                ...MockData.featuredBooks,
                ...MockData.trendingBooks,
                ...MockData.continueReading,
              ].firstWhere(
                (b) => b.id == id,
                orElse: () => MockData.featuredBooks.first,
              );

          final pdfUrl = state.uri.queryParameters['pdfUrl'];
          return PDFReaderScreen(book: book, pdfUrl: pdfUrl);
        },
      ),

      GoRoute(
        path: AppRoutes.audio,
        name: 'audio',
        builder: (context, state) {
          final id = state.pathParameters['id']!;

          final book =
              [
                ...MockData.featuredBooks,
                ...MockData.trendingBooks,
                ...MockData.continueReading,
              ].firstWhere(
                (b) => b.id == id,
                orElse: () => MockData.featuredBooks.first,
              );

          const chapters = MockData.atomicHabitsChapters;
          return ListenBookScreen(book: book, chapters: chapters);
        },
      ),

      GoRoute(
        path: AppRoutes.notifications,
        name: 'notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),

      GoRoute(
        path: AppRoutes.borrowHistory,
        name: 'borrowHistory',
        builder: (context, state) => const BorrowHistoryScreen(),
      ),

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
