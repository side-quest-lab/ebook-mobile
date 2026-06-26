import 'package:e_book_library/config/app_config.dart';
import 'package:e_book_library/config/env.dart';
import 'package:e_book_library/core/network/api_error.dart';
import 'package:e_book_library/features/auth/domain/auth_repository.dart';
import 'package:e_book_library/features/auth/presentation/providers/auth_provider.dart';
import 'package:e_book_library/features/auth/presentation/screens/change_password_screen.dart';
import 'package:e_book_library/shared/data/api/api_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _ChangePasswordCall {
  _ChangePasswordCall(this.oldPassword, this.newPassword);
  final String oldPassword;
  final String newPassword;
}

List<_ChangePasswordCall> _capturingCalls(_MockAuthRepository repo) {
  final List<_ChangePasswordCall> calls = <_ChangePasswordCall>[];
  when(() => repo.changePassword(
        oldPassword: any(named: 'oldPassword'),
        newPassword: any(named: 'newPassword'),
      )).thenAnswer((Invocation invocation) async {
    calls.add(
      _ChangePasswordCall(
        invocation.namedArguments[#oldPassword]! as String,
        invocation.namedArguments[#newPassword]! as String,
      ),
    );
  });
  return calls;
}

Widget _harness(_MockAuthRepository repo) {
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
    child: const MaterialApp(home: ChangePasswordScreen()),
  );
}

void main() {
  testWidgets('renders three password fields and a submit button',
      (WidgetTester tester) async {
    final _MockAuthRepository repo = _MockAuthRepository();
    _capturingCalls(repo);

    await tester.pumpWidget(_harness(repo));
    await tester.pumpAndSettle();

    expect(find.text('Current password'), findsOneWidget);
    expect(find.text('New password'), findsOneWidget);
    expect(find.text('Confirm new password'), findsOneWidget);
    expect(find.text('Update password'), findsOneWidget);
  });

  testWidgets('rejects when new password is too short',
      (WidgetTester tester) async {
    final _MockAuthRepository repo = _MockAuthRepository();
    final List<_ChangePasswordCall> calls = _capturingCalls(repo);

    await tester.pumpWidget(_harness(repo));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'oldpass123');
    await tester.enterText(find.byType(TextField).at(1), 'short');
    await tester.enterText(find.byType(TextField).at(2), 'short');
    await tester.tap(find.text('Update password'));
    await tester.pumpAndSettle();

    expect(find.text('New password must be at least 8 characters'),
        findsOneWidget);
    expect(calls, isEmpty);
  });

  testWidgets('rejects when confirm does not match',
      (WidgetTester tester) async {
    final _MockAuthRepository repo = _MockAuthRepository();
    final List<_ChangePasswordCall> calls = _capturingCalls(repo);

    await tester.pumpWidget(_harness(repo));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'oldpass123');
    await tester.enterText(find.byType(TextField).at(1), 'newpass123');
    await tester.enterText(find.byType(TextField).at(2), 'different456');
    await tester.tap(find.text('Update password'));
    await tester.pumpAndSettle();

    expect(find.text('Passwords do not match'), findsOneWidget);
    expect(calls, isEmpty);
  });

  testWidgets('rejects when new password equals current',
      (WidgetTester tester) async {
    final _MockAuthRepository repo = _MockAuthRepository();
    final List<_ChangePasswordCall> calls = _capturingCalls(repo);

    await tester.pumpWidget(_harness(repo));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'samepass1');
    await tester.enterText(find.byType(TextField).at(1), 'samepass1');
    await tester.enterText(find.byType(TextField).at(2), 'samepass1');
    await tester.tap(find.text('Update password'));
    await tester.pumpAndSettle();

    expect(find.text('New password must differ from current'), findsOneWidget);
    expect(calls, isEmpty);
  });

  testWidgets('happy path calls changePassword with both passwords',
      (WidgetTester tester) async {
    final _MockAuthRepository repo = _MockAuthRepository();
    final List<_ChangePasswordCall> calls = _capturingCalls(repo);

    await tester.pumpWidget(_harness(repo));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'oldpass123');
    await tester.enterText(find.byType(TextField).at(1), 'newpass456');
    await tester.enterText(find.byType(TextField).at(2), 'newpass456');
    await tester.tap(find.text('Update password'));
    await tester.pumpAndSettle();

    expect(calls, hasLength(1));
    expect(calls.first.oldPassword, 'oldpass123');
    expect(calls.first.newPassword, 'newpass456');
  });

  testWidgets('surfaces repository errors inline',
      (WidgetTester tester) async {
    final _MockAuthRepository repo = _MockAuthRepository();
    when(() => repo.changePassword(
          oldPassword: any(named: 'oldPassword'),
          newPassword: any(named: 'newPassword'),
        )).thenThrow(
      const ApiFailure(
        code: 'VALIDATION_ERROR',
        message: 'Old password is incorrect',
        fieldErrors: <String, String>{'oldPassword': 'Old password is incorrect'},
      ),
    );

    await tester.pumpWidget(_harness(repo));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'wrong-old-pw');
    await tester.enterText(find.byType(TextField).at(1), 'newpass456');
    await tester.enterText(find.byType(TextField).at(2), 'newpass456');
    await tester.tap(find.text('Update password'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Old password is incorrect'), findsOneWidget);
    expect(find.text('Update password'), findsOneWidget);
  });
}