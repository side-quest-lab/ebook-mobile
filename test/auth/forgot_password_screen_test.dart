import 'package:e_book_library/config/app_config.dart';
import 'package:e_book_library/config/env.dart';
import 'package:e_book_library/core/network/api_error.dart';
import 'package:e_book_library/features/auth/domain/auth_repository.dart';
import 'package:e_book_library/features/auth/presentation/providers/auth_provider.dart';
import 'package:e_book_library/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:e_book_library/shared/data/api/api_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

Widget _harness(AuthRepository repo) {
  return ProviderScope(
    overrides: <Override>[
      appConfigProvider.overrideWithValue(
        const AppConfig(
          env: AppEnv.dev,
          apiBaseUrl: 'http://localhost:8000',
          presignedHostAllowlist: <String>[],
        ),
      ),
      authRepositoryProvider.overrideWithValue(repo),
    ],
    child: const MaterialApp(home: ForgotPasswordScreen()),
  );
}

void main() {
  testWidgets('shows validation error for empty email', (WidgetTester tester) async {
    final _MockAuthRepository repo = _MockAuthRepository();
    await tester.pumpWidget(_harness(repo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Send reset link'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email'), findsOneWidget);
    verifyNever(() => repo.forgotPassword(any()));
  });

  testWidgets('happy path calls forgotPassword and shows success copy',
      (WidgetTester tester) async {
    final _MockAuthRepository repo = _MockAuthRepository();
    when(() => repo.forgotPassword(any())).thenAnswer((_) async {});

    await tester.pumpWidget(_harness(repo));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'jane@example.com');
    await tester.tap(find.text('Send reset link'));
    await tester.pumpAndSettle();

    verify(() => repo.forgotPassword('jane@example.com')).called(1);
    expect(
      find.text("We've sent a reset link if the address is on file."),
      findsOneWidget,
    );
    expect(find.text('Resend link'), findsOneWidget);
  });

  testWidgets('surfaces repository errors inline', (WidgetTester tester) async {
    final _MockAuthRepository repo = _MockAuthRepository();
    when(() => repo.forgotPassword(any())).thenThrow(
      const ApiFailure(code: 'UNKNOWN', message: 'Network unavailable'),
    );

    await tester.pumpWidget(_harness(repo));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'jane@example.com');
    await tester.tap(find.text('Send reset link'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Network unavailable'), findsOneWidget);
    expect(find.text('Send reset link'), findsOneWidget);
  });
}