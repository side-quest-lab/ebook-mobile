import 'package:ebook_mobile/app/app.dart';
import 'package:ebook_mobile/core/network/api_client.dart';
import 'package:ebook_mobile/core/widgets/page_heading.dart';
import 'package:ebook_mobile/features/catalog/book_cover.dart';
import 'package:ebook_mobile/features/catalog/book_details_screen.dart';
import 'package:ebook_mobile/features/catalog/catalog_api.dart';
import 'package:ebook_mobile/features/catalog/catalog_models.dart';
import 'package:ebook_mobile/features/catalog/catalog_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_helpers.dart';

const _bookOne = {
  'id': 'b1',
  'title': 'Small Seasons',
  'author': 'Mara Lin',
  'cover_url': null,
  'rating': 4.6,
  'rating_count': 24,
  'formats': ['pdf', 'audiobook'],
  'status': 'available',
  'available_copies': 2,
};

const _bookTwo = {
  'id': 'b2',
  'title': 'Salt Letters',
  'author': 'Nina Voss',
  'cover_url': null,
  'rating': 4.3,
  'rating_count': 12,
  'formats': ['pdf'],
  'status': 'available',
  'available_copies': 1,
};

Future<void> _signInToApp(WidgetTester tester, MockReply reply) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MainApp(api: MockApiClient(reply), bypassAuth: false),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Sign in'));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byKey(const ValueKey('email')),
    'sam@example.com',
  );
  await tester.enterText(find.byKey(const ValueKey('password')), 'my password');
  await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'default app bypasses login directly into 4-tab Home and reloads Continue reading after sign-in',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MainApp(
          api: MockApiClient((path, _, accessToken) {
            if (path == '/api/auth/login') return testSession;
            if (path.startsWith('/api/users/continue-reading')) {
              expect(accessToken, 'access-1');
              return [
                {
                  'progress_id': 'p1',
                  'book_id': 'b1',
                  'title': 'Small Seasons',
                  'author': 'Mara Lin',
                  'progress_percent': 40,
                  'current_page': 42,
                },
              ];
            }
            if (path.startsWith('/api/books/featured')) return [_bookOne];
            if (path.startsWith('/api/books/trending')) return [_bookTwo];
            return const <Object?>[];
          }),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text('Continue reading'), findsNothing);

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('email')),
        'sam@example.com',
      );
      await tester.enterText(
        find.byKey(const ValueKey('password')),
        'my password',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.text('Continue reading'), findsOneWidget);
      expect(find.text('Page 42 · 40%'), findsOneWidget);
    },
  );

  testWidgets(
    '4-tab shell displays Home, Browse, My Library, Profile, View all, and BookDetails',
    (tester) async {
      await _signInToApp(tester, (path, _, _) {
        if (path == '/api/auth/login') return testSession;
        if (path == '/api/categories') {
          return [
            {'id': 'c1', 'name': 'Fiction', 'book_count': 4},
          ];
        }
        if (path == '/api/banners') {
          return [
            {
              'id': 'ban1',
              'title': 'Orchard Stories',
              'subtitle': 'Seasonal picks',
              'image_url': '',
              'book_id': 'b1',
              'display_order': 1,
            },
          ];
        }
        if (path.startsWith('/api/users/continue-reading')) {
          return [
            {
              'progress_id': 'p1',
              'book_id': 'b1',
              'title': 'Small Seasons',
              'author': 'Mara Lin',
              'progress_percent': 35,
              'current_page': 36,
            },
          ];
        }
        if (path.startsWith('/api/books/featured')) return [_bookOne];
        if (path.startsWith('/api/books/trending')) return [_bookTwo];
        if (path.startsWith('/api/books?')) return [_bookOne, _bookTwo];
        if (path == '/api/books/b1') {
          return {..._bookOne, 'description': 'Restoring a childhood orchard.'};
        }
        if (path.startsWith('/api/books/b1/reviews')) return const <Object?>[];
        if (path.startsWith('/api/books/b1/similar')) return [_bookTwo];
        return const <Object?>[];
      });

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text('Seasonal picks'), findsOneWidget);
      expect(find.text('Continue reading'), findsOneWidget);
      expect(find.text('Featured'), findsOneWidget);
      expect(find.text('Trending'), findsOneWidget);

      await tester.tap(find.text('View all →').first);
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(PageHeading, 'Featured books'),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('View featured book →'));
      await tester.pumpAndSettle();
      expect(find.text('Book details'), findsOneWidget);
      expect(find.text('Restoring a childhood orchard.'), findsOneWidget);
      expect(find.text('Borrow book'), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Fiction'));
      await tester.pumpAndSettle();
      expect(find.text('2 books in Fiction'), findsOneWidget);
      await tester.tap(find.text('Fiction'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('All categories'));
      await tester.pumpAndSettle();
      expect(find.text('2 books'), findsOneWidget);

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fiction'));
      await tester.pumpAndSettle();
      expect(find.text('2 books in Fiction'), findsOneWidget);

      await tester.tap(find.text('My Library'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(PageHeading, 'My Library'), findsOneWidget);
      expect(find.text('No active loans'), findsOneWidget);

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(PageHeading, 'Profile'), findsOneWidget);
      expect(find.text('Sam Reader'), findsOneWidget);
    },
  );

  testWidgets('CatalogScreen filters, searches, and retries pagination error', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final requestedPaths = <String>[];
    var pageTwoAttempts = 0;
    final fullPage = [
      for (var i = 0; i < 20; i++)
        {
          'id': 'b$i',
          'title': 'Book $i',
          'author': 'Author $i',
          'formats': ['pdf'],
          'status': 'available',
          'available_copies': 1,
        },
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: CatalogScreen(
              client: MockApiClient((path, _, _) {
                requestedPaths.add(path);
                if (path == '/api/books?limit=20') return fullPage;
                if (path == '/api/books?offset=20&limit=20') {
                  if (++pageTwoAttempts == 1) {
                    throw const ApiFailure('NETWORK_ERROR', 'Offline');
                  }
                  return [_bookTwo];
                }
                if (path.startsWith('/api/books?limit=20&format=audiobook')) {
                  return const <Object?>[];
                }
                if (path.startsWith('/api/books/search')) {
                  return [_bookOne];
                }
                return const <Object?>[];
              }),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('20 books'), findsOneWidget);
    await tester.ensureVisible(find.text('Load more'));
    await tester.tap(find.text('Load more'));
    await tester.pumpAndSettle();
    expect(find.text('Couldn’t load more books'), findsOneWidget);

    await tester.ensureVisible(find.text('Try again'));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('21 books'), findsOneWidget);

    await tester.ensureVisible(find.text('Filter'));
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Audiobook'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply filters'));
    await tester.pumpAndSettle();

    expect(find.text('No books match these filters'), findsOneWidget);
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('20 books'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'small');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('1 result for “small”'), findsOneWidget);
    expect(
      requestedPaths.any((p) => p.startsWith('/api/books/search?q=small')),
      isTrue,
    );
  });

  testWidgets('BookCard renders multi-format badge and hides unrated star', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 180,
            child: BookCard(
              book: const BookItem(
                id: 'b3',
                title: 'Pine Road',
                author: 'Owen Low',
                formats: ['pdf', 'audiobook'],
                status: 'available',
                availableCopies: 1,
              ),
              onTap: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('PDF, Audiobook'), findsOneWidget);
    expect(find.text('Available'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsNothing);
    expect(find.byIcon(Icons.bookmark_border_rounded), findsNothing);
  });

  testWidgets('BookDetailsScreen opens summary and reviews sheets', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final api = CatalogApi(
      MockApiClient((path, _, _) {
        if (path == '/api/books/b1') {
          return {
            ..._bookOne,
            'description': 'A quiet year in the orchard.',
            'shelf_location': 'B-12',
          };
        }
        if (path == '/api/books/b1/summary') {
          return {
            'id': 'b1',
            'title': 'Small Seasons',
            'summary': 'Short summary text.',
            'key_points': ['Point one'],
          };
        }
        if (path.startsWith('/api/books/b1/reviews')) {
          return [
            {
              'id': 'r1',
              'book_id': 'b1',
              'user_name': 'Alex',
              'rating': 5,
              'content': 'Quiet and observed.',
            },
          ];
        }
        if (path.startsWith('/api/books/b1/similar')) return [_bookTwo];
        fail('Unexpected path: $path');
      }),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: BookDetailsScreen(api: api, bookId: 'b1'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Shelf B-12'), findsOneWidget);
    expect(find.text('4.6 · 24 ratings'), findsOneWidget);
    expect(find.text('Similar books'), findsOneWidget);

    await tester.tap(find.text('Read summary'));
    await tester.pumpAndSettle();
    expect(find.text('Short summary text.'), findsOneWidget);
    expect(find.text('• Point one'), findsOneWidget);

    Navigator.of(tester.element(find.text('Short summary text.'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('View all →'));
    await tester.pumpAndSettle();
    expect(find.text('5 / 5 · Alex'), findsNWidgets(2));
  });
}
