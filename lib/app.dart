import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/auth/auth_lifecycle_providers.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/domain/entities/auth_state.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'shared/data/api/api_providers.dart';

class App extends ConsumerStatefulWidget {
  const App({super.key});

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  late final GoRouter _router;
  late final AuthListenable _authListenable;
  late final StreamSubscription<String> _deepLinkSub;

  @override
  void initState() {
    super.initState();
    _authListenable = AuthListenable(_readAuth());
    _router = AppRouter.build(authListenable: _authListenable);
    ref.read(authStateProvider);
    _deepLinkSub = ref
        .read(deepLinkHandlerProvider)
        .locations
        .listen(_handleDeepLink);
    ref.read(authLifecycleProvider);
    ref.read(fcmNotificationsBridgeProvider);
  }

  AuthState _readAuth() {
    final AsyncValue<AuthState> value = ref.read(authStateProvider);
    return value.value ?? const AuthInitial();
  }

  void _handleDeepLink(String location) {
    _router.go(location);
  }

  @override
  void dispose() {
    _deepLinkSub.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authStateProvider, (
      AsyncValue<AuthState>? previous,
      AsyncValue<AuthState> next,
    ) {
      final AuthState? value = next.value;
      _authListenable.update(value ?? const AuthInitial());
    });
    return MaterialApp.router(
      title: 'e-book library',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: _router,
    );
  }
}
