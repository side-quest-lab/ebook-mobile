import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GoRouterConfig config = ref.watch(routerConfigProvider);
    return MaterialApp.router(
      title: 'e-book library',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: config.router,
    );
  }
}

class GoRouterConfig {
  const GoRouterConfig(this.router);
  final dynamic router;
}

final Provider<GoRouterConfig> routerConfigProvider = Provider<GoRouterConfig>((
  Ref ref,
) {
  // Phase 1 boots as authenticated=false so the splash routes to /login.
  // Phase 2 will wire this to authStateProvider.
  const bool isAuthenticated = false;
  return GoRouterConfig(AppRouter.build(isAuthenticated: isAuthenticated));
});
