import 'package:e_book_library/config/app_config.dart';
import 'package:e_book_library/config/env.dart';
import 'package:e_book_library/features/stats/domain/entities/reading_goal.dart';
import 'package:e_book_library/features/stats/presentation/providers/stats_providers.dart';
import 'package:e_book_library/features/stats/presentation/screens/goals_screen.dart';
import 'package:e_book_library/shared/data/api/api_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const ReadingGoal _seedGoal = ReadingGoal(
  id: 'g-1',
  type: 'PAGES',
  targetValue: 100,
  currentValue: 12,
  periodStart: '2026-06-01',
  periodEnd: '2026-06-30',
);

Future<void> Function(String) _capturingDelete(List<String> calls) {
  return (String id) async {
    calls.add(id);
  };
}

Widget _harness({
  required List<String> deleted,
}) {
  return ProviderScope(
    overrides: <Override>[
      appConfigProvider.overrideWithValue(
        const AppConfig(
          env: AppEnv.dev,
          apiBaseUrl: 'http://localhost:8000',
          presignedHostAllowlist: <String>[],
        ),
      ),
      goalsProvider.overrideWith(
        (Ref ref) async => <ReadingGoal>[_seedGoal],
      ),
      deleteGoalProvider.overrideWith(
        (Ref ref) => _capturingDelete(deleted),
      ),
    ],
    child: const MaterialApp(home: GoalsScreen()),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets(
    'overflow menu opens, Delete entry shows the confirmation dialog',
    (WidgetTester tester) async {
      final List<String> deleted = <String>[];
      await tester.pumpWidget(_harness(deleted: deleted));
      await tester.pumpAndSettle();

      expect(find.text('PAGES'), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('goal-menu-g-1')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey<String>('goal-menu-g-1')));
      await tester.pumpAndSettle();

      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey<String>('goal-menu-delete')));
      await tester.pumpAndSettle();

      expect(find.text('Delete goal?'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(deleted, isEmpty);
    },
  );

  testWidgets(
    'confirming the dialog calls deleteGoalProvider with the goal id',
    (WidgetTester tester) async {
      final List<String> deleted = <String>[];
      await tester.pumpWidget(_harness(deleted: deleted));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey<String>('goal-menu-g-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('goal-menu-delete')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(deleted, <String>['g-1']);
    },
  );

  testWidgets(
    'cancelling the dialog does not call delete',
    (WidgetTester tester) async {
      final List<String> deleted = <String>[];
      await tester.pumpWidget(_harness(deleted: deleted));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey<String>('goal-menu-g-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('goal-menu-delete')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await tester.pumpAndSettle();

      expect(deleted, isEmpty);
      expect(find.text('Delete goal?'), findsNothing);
    },
  );
}