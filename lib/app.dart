import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/domain/entities/auth_state.dart';
import 'features/auth/presentation/providers/auth_provider.dart';

class App extends ConsumerStatefulWidget {
  const App({super.key});

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  late final GoRouter _router;
  late final AuthListenable _authListenable;

  @override
  void initState() {
    super.initState();
    _authListenable = AuthListenable(_readAuth());
    _router = AppRouter.build(authListenable: _authListenable);
    ref.read(authStateProvider);
  }

  AuthState _readAuth() {
    final AsyncValue<AuthState> value = ref.read(authStateProvider);
    return value.value ?? const AuthInitial();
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
