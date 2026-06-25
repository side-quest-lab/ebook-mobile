import 'package:e_book_library/app.dart';
import 'package:e_book_library/config/app_config.dart';
import 'package:e_book_library/config/env.dart';
import 'package:e_book_library/core/auth/auth_lifecycle_providers.dart';
import 'package:e_book_library/core/push/fcm_service.dart';
import 'package:e_book_library/core/router/deep_link_handler.dart';
import 'package:e_book_library/shared/data/api/api_providers.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('App boots and shows splash before auth decision', (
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
        overrides: <Override>[
          appConfigProvider.overrideWithValue(config),
          deepLinkHandlerProvider.overrideWithValue(DeepLinkHandler()),
          fcmServiceProvider.overrideWithValue(NoopFcmService()),
          appVersionProvider.overrideWithValue('1.0.0+1'),
        ],
        child: const App(),
      ),
    );
    await tester.pump();

    expect(find.text('e-book library'), findsWidgets);
  });
}
