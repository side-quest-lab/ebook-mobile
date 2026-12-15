import 'dart:async';

import 'package:animations/animations.dart';
import 'package:ebook_mobile/app/app.dart';
import 'package:ebook_mobile/core/network/api_client.dart';
import 'package:ebook_mobile/core/widgets/page_heading.dart';
import 'package:ebook_mobile/features/auth/auth_api.dart';
import 'package:ebook_mobile/features/auth/auth_controller.dart';
import 'package:ebook_mobile/features/catalog/catalog_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_helpers.dart';

Future<void> _open(WidgetTester tester, String label) async {
  final button = find
      .ancestor(
        of: find.text(label),
        matching: find.bySubtype<ButtonStyleButton>(),
      )
      .last;
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, String key, String value) async {
  final field = find.byKey(ValueKey(key));
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
  await tester.pump();
}

Future<void> _start(WidgetTester tester, MockReply reply) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MainApp(api: MockApiClient(reply), bypassAuth: false),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final reducedMotion in [false, true]) {
    testWidgets('auth motion respects the platform setting ($reducedMotion)', (
      tester,
    ) async {
      tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: reducedMotion);
      addTearDown(
        tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final response = Completer<Json>();
      await _start(tester, (path, _, _) {
        if (isDiscoveryPath(path)) return const <Object?>[];
        expect(path, '/api/auth/login');
        return response.future;
      });

      await tester.tap(find.text('Sign in'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      final fade = find.ancestor(
        of: find.widgetWithText(PageHeading, 'Sign in'),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is FadeTransition &&
              widget.opacity.value > 0 &&
              widget.opacity.value < 1,
        ),
      );
      expect(fade, reducedMotion ? findsNothing : findsOneWidget);
      expect(
        find.byType(PageTransitionSwitcher),
        reducedMotion ? findsNothing : findsOneWidget,
      );
      await tester.pumpAndSettle();

      await _enter(tester, 'email', 'sam@example.com');
      await _enter(tester, 'password', 'my password');
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pump();
      expect(find.text('Please wait…'), findsOneWidget);
      expect(
        find.byType(CircularProgressIndicator),
        reducedMotion ? findsNothing : findsOneWidget,
      );
      response.complete(testSession);
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
    });
  }

  test('concurrent protected requests share one token refresh', () async {
    final refreshStarted = Completer<void>();
    final rotatedTokens = Completer<Json>();
    var refreshes = 0;
    final accessTokens = <String?>[];
    final controller = AuthController(
      AuthApi(
        MockApiClient((path, body, token) {
          switch (path) {
            case '/api/auth/login':
              return testSession;
            case '/api/auth/me':
              accessTokens.add(token);
              if (token == 'access-1') {
                throw const ApiFailure('UNAUTHORIZED', 'Unauthorized');
              }
              return testAccount;
            case '/api/auth/refresh':
              refreshes++;
              expect(body, {'refresh_token': 'refresh-1'});
              if (!refreshStarted.isCompleted) refreshStarted.complete();
              return rotatedTokens.future;
            default:
              fail('Unexpected request: $path');
          }
        }),
      ),
    );
    addTearDown(controller.dispose);

    await controller.signIn({
      'email': 'sam@example.com',
      'password': 'password',
    });
    final pending = Future.wait([
      controller.reloadAccount(),
      controller.reloadAccount(),
    ]);
    await refreshStarted.future;
    rotatedTokens.complete({
      'access_token': 'access-2',
      'refresh_token': 'refresh-2',
    });

    await pending;
    expect(refreshes, 1);
    expect(accessTokens, ['access-1', 'access-1', 'access-2', 'access-2']);
    expect(controller.account?.email, 'sam@example.com');
  });

  testWidgets('onboarding shows primary actions without Keep browsing', (
    tester,
  ) async {
    await _start(tester, (_, _, _) => fail('Unexpected request'));

    expect(find.text('Find your next read'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('Create an account'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Keep browsing'), findsNothing);
  });

  testWidgets('onboarding carousel swipes across slides and dots jump back', (
    tester,
  ) async {
    await _start(tester, (_, _, _) => fail('Unexpected request'));

    expect(find.text('Find your next read'), findsOneWidget);
    for (var i = 1; i <= 3; i++) {
      final size = tester.getSize(find.bySemanticsLabel('Slide $i of 3'));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }

    await tester.drag(find.byType(PageView), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(find.text('Read or listen anywhere'), findsOneWidget);

    await tester.drag(find.byType(PageView), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(find.text('Your personal shelf'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Slide 1 of 3'));
    await tester.pumpAndSettle();
    expect(find.text('Find your next read'), findsOneWidget);
  });

  testWidgets('catalog shows skeletons on first load and retry copy on error', (
    tester,
  ) async {
    var attempts = 0;
    final pending = Completer<Object?>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: CatalogScreen(
              client: MockApiClient((path, _, _) {
                expect(path, '/api/books?limit=20');
                if (++attempts == 1) return pending.future;
                return [
                  {
                    'id': 'b1',
                    'title': 'Small Seasons',
                    'author': 'Mara Lin',
                    'formats': ['pdf'],
                  },
                ];
              }),
              signedIn: true,
              onExit: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.bySemanticsLabel('Loading books'), findsOneWidget);
    expect(find.byType(Card), findsNWidgets(3));

    pending.completeError(const ApiFailure('SERVER_ERROR', 'Internal error'));
    await tester.pumpAndSettle();
    expect(find.text('Couldn’t load books'), findsOneWidget);

    await _open(tester, 'Try again');
    expect(find.text('Small Seasons'), findsWidgets);
    expect(find.text('Mara Lin'), findsOneWidget);
    expect(find.text('PDF'), findsOneWidget);
  });

  testWidgets('sign-in error preserves email, then sign-out revokes session', (
    tester,
  ) async {
    await _start(tester, (path, body, _) {
      if (isDiscoveryPath(path)) return const <Object?>[];
      if (path.endsWith('/login')) {
        expect(body!['email'], 'sam@example.com');
        if (body['password'] == 'wrong') {
          throw const ApiFailure('UNAUTHORIZED', 'Invalid email or password');
        }
        return testSession;
      }
      expect(path, '/api/auth/logout');
      expect(body, {'refresh_token': 'refresh-1'});
      return null;
    });
    await _open(tester, 'Sign in');
    await _enter(tester, 'email', 'sam@example.com');
    await _enter(tester, 'password', 'wrong');
    await _open(tester, 'Sign in');
    expect(find.text('Check your email and password.'), findsOneWidget);
    expect(find.text('sam@example.com'), findsOneWidget);
    await _enter(tester, 'password', 'correct password');
    await _open(tester, 'Try signing in again');
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Sam Reader'), findsOneWidget);
    await _open(tester, 'Sign out');
    expect(
      find.widgetWithText(AlertDialog, 'Sign out of E-Library?'),
      findsOneWidget,
    );
    await _open(tester, 'Cancel');
    expect(find.text('Sam Reader'), findsOneWidget);
    await _open(tester, 'Sign out');
    await _open(tester, 'Sign out');
    expect(find.text('Find your next read'), findsOneWidget);
  });

  testWidgets('registration can retry verification and accept a pasted link', (
    tester,
  ) async {
    var verificationRequests = 0;
    await _start(tester, (path, body, accessToken) {
      switch (path) {
        case '/api/auth/register':
          expect(body, {
            'first_name': 'Sam',
            'last_name': 'Reader',
            'email': 'sam@example.com',
            'password': 'my password',
          });
          return {
            ...testSession,
            'user': {...testAccount, 'email_verified': false},
          };
        case '/api/auth/resend-verification':
          expect(body, {'email': 'sam@example.com'});
          if (++verificationRequests == 1) {
            throw const ApiFailure('INTERNAL_ERROR', 'Internal server error');
          }
          return null;
        case '/api/auth/verify-email':
          expect(body, {'token': 'abc123'});
          return null;
        case '/api/auth/me':
          expect(accessToken, 'access-1');
          return testAccount;
        default:
          if (isDiscoveryPath(path)) return const <Object?>[];
          fail('Unexpected request: $path');
      }
    });
    await _open(tester, 'Create an account');
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('first_name'))).dy,
      tester.getTopLeft(find.byKey(const ValueKey('last_name'))).dy,
    );
    await _enter(tester, 'first_name', 'Sam');
    await _enter(tester, 'last_name', 'Reader');
    await _enter(tester, 'email', 'sam@example.com');
    await _enter(tester, 'password', 'my password');
    await _open(tester, 'Create account');
    expect(
      find.text('Couldn’t send the verification email. Try again.'),
      findsOneWidget,
    );
    expect(find.text('Check your inbox'), findsNothing);
    await _open(tester, 'Send verification link');
    await _open(tester, 'Send verification link');
    expect(find.text('Check your inbox'), findsOneWidget);
    await _open(tester, 'Paste verification link');
    await _enter(
      tester,
      'link',
      'https://library.example/account/verify-email?token=abc123',
    );
    await _open(tester, 'Continue');
    expect(find.widgetWithText(PageHeading, 'Email verified'), findsOneWidget);
    await _open(tester, 'Continue');
    expect(find.text('Sam Reader'), findsOneWidget);
    expect(find.text('Verify email'), findsNothing);
  });

  testWidgets(
    'password reset accepts warm and cold links and checks confirmation',
    (tester) async {
      tester.binding.platformDispatcher.defaultRouteNameTestValue =
          'elibrary://reset-password?token=cold-start';
      addTearDown(
        tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
      );
      await _start(tester, (path, body, _) {
        if (path == '/api/auth/forgot-password?platform=mobile') {
          expect(body, {'email': 'sam@example.com'});
          return null;
        }
        expect(path, '/api/auth/reset-password');
        expect(body, {
          'token': 'warm-start',
          'new_password': 'new long password',
        });
        return null;
      });
      expect(find.text('Reset password'), findsOneWidget);
      await tester.binding.handlePushRoute(
        'elibrary://reset-password?token=first&token=second',
      );
      await tester.pumpAndSettle();
      expect(find.text('This link has expired'), findsOneWidget);
      await _open(tester, 'Send a new reset link');
      await _enter(tester, 'email', 'sam@example.com');
      await _open(tester, 'Send reset link');
      expect(find.text('Check your inbox'), findsOneWidget);
      expect(
        await tester.binding.handlePushRoute(
          'elibrary://reset-password?token=warm-start',
        ),
        isTrue,
      );
      await tester.pumpAndSettle();
      await _enter(tester, 'new_password', 'new long password');
      await _enter(tester, 'confirmation', 'different password');
      await _open(tester, 'Set new password');
      expect(find.text('Passwords don’t match.'), findsOneWidget);
      await _enter(tester, 'confirmation', 'new long password');
      await _open(tester, 'Set new password');
      expect(
        find.widgetWithText(PageHeading, 'Password updated'),
        findsOneWidget,
      );
    },
  );

  testWidgets('password change retries once with the rotated access token', (
    tester,
  ) async {
    var refreshes = 0;
    await _start(tester, (path, body, accessToken) {
      switch (path) {
        case '/api/auth/login':
          return testSession;
        case '/api/auth/change-password':
          expect(body, {
            'old_password': 'my password',
            'new_password': 'updated password',
          });
          if (accessToken == 'access-1') {
            throw const ApiFailure('UNAUTHORIZED', 'Unauthorized');
          }
          expect(accessToken, 'access-2');
          return null;
        case '/api/auth/refresh':
          refreshes++;
          expect(body, {'refresh_token': 'refresh-1'});
          return {'access_token': 'access-2', 'refresh_token': 'refresh-2'};
        default:
          if (isDiscoveryPath(path)) return const <Object?>[];
          fail('Unexpected request: $path');
      }
    });
    await _open(tester, 'Sign in');
    await _enter(tester, 'email', 'sam@example.com');
    await _enter(tester, 'password', 'my password');
    await _open(tester, 'Sign in');
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await _open(tester, 'Change password');
    await _enter(tester, 'old_password', 'my password');
    await _enter(tester, 'new_password', 'updated password');
    await _enter(tester, 'confirmation', 'updated password');
    await _open(tester, 'Update password');
    expect(
      find.widgetWithText(PageHeading, 'Password updated'),
      findsOneWidget,
    );
    expect(refreshes, 1);
  });
}
