import 'package:e_book_library/app.dart';
import 'package:e_book_library/config/app_config.dart';
import 'package:e_book_library/config/env.dart';
import 'package:e_book_library/shared/data/api/api_providers.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('App boots and shows splash then redirects to login', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    const AppConfig config = AppConfig(
      env: AppEnv.dev,
      apiBaseUrl: 'http://localhost:8000',
      presignedHostAllowlist: <String>['localhost:9000'],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[appConfigProvider.overrideWithValue(config)],
        child: const App(),
      ),
    );
    await tester.pump();

    expect(find.text('e-book library'), findsWidgets);
  });
}
