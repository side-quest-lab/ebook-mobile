import 'package:app_links/app_links.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import 'app.dart';
import 'config/app_config.dart';
import 'core/auth/auth_lifecycle_providers.dart';
import 'core/push/fcm_service.dart';
import 'core/router/deep_link_handler.dart';
import 'core/storage/hive_init.dart';
import 'shared/data/api/api_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ),
  );

  await HiveInit.bootstrap();
  final AppConfig config = await AppConfig.load();

  final DeepLinkHandler deepLinkHandler = DeepLinkHandler();
  final AppLinks appLinks = AppLinks();
  final Uri? initialUri = await appLinks.getInitialLink();
  if (initialUri != null) {
    deepLinkHandler.handle(initialUri);
  }
  appLinks.uriLinkStream.listen(deepLinkHandler.handle);

  FcmService fcmService = NoopFcmService();
  try {
    await Firebase.initializeApp();
    final FirebaseFcmService real = FirebaseFcmService();
    await real.initialize();
    if (real.isReady) {
      fcmService = real;
    }
  } on Object catch (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'main',
      ),
    );
  }

  runApp(
    ProviderScope(
      overrides: <Override>[
        appConfigProvider.overrideWithValue(config),
        deepLinkHandlerProvider.overrideWithValue(deepLinkHandler),
        fcmServiceProvider.overrideWithValue(fcmService),
        appVersionProvider.overrideWithValue('1.0.0+1'),
      ],
      child: const App(),
    ),
  );
}
