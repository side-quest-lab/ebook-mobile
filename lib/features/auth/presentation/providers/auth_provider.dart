import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/secure_token_store.dart';
import '../../../../shared/data/api/api_providers.dart';
import '../../data/auth_repository_impl.dart';
import '../../domain/auth_repository.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/entities/auth_state.dart';
import '../../domain/entities/user.dart';

final Provider<AuthRepository> authRepositoryProvider =
    Provider<AuthRepository>((Ref ref) {
      final DioClient dio = ref.watch(dioClientProvider);
      final SecureTokenStore store = ref.watch(secureTokenStoreProvider);
      final AuthRepositoryImpl repo = AuthRepositoryImpl(
        dioClient: dio,
        tokenStore: store,
      );
      dio.authInterceptor.attachRefresher(() async {
        try {
          await repo.refresh();
          return true;
        } on Object {
          return false;
        }
      });
      return repo;
    });

class AuthController extends AsyncNotifier<AuthState> {
  late final AuthRepository _repository;

  @override
  Future<AuthState> build() async {
    _repository = ref.read(authRepositoryProvider);
    final bool restored = await _repository.tryRestoreSession();
    if (!restored) return const Unauthenticated();
    try {
      final User user = await _repository.me();
      return Authenticated(
        user: user,
        session: const AuthSession(
          accessToken: '',
          refreshToken: '',
          tokenType: 'Bearer',
          expiresIn: 0,
          refreshExpiresIn: 0,
        ),
      );
    } on ApiFailure catch (failure) {
      if (failure.isUnauthorized) return const Unauthenticated();
      return AuthError(failure);
    }
  }

  Future<void> login({required String email, required String password}) async {
    state = const AsyncValue<AuthState>.loading();
    try {
      final AuthResult result = await _repository.login(
        email: email,
        password: password,
      );
      state = AsyncValue<AuthState>.data(
        Authenticated(user: result.user, session: result.session),
      );
    } on ApiFailure catch (failure) {
      state = AsyncValue<AuthState>.data(
        Unauthenticated(
          message: failure.message,
          fieldErrors: failure.fieldErrors,
        ),
      );
    } catch (e, st) {
      state = AsyncValue<AuthState>.error(_repository.mapError(e), st);
    }
  }

  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    state = const AsyncValue<AuthState>.loading();
    try {
      final AuthSession session = await _repository.register(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
      );
      final User user = await _repository.me();
      state = AsyncValue<AuthState>.data(
        Authenticated(user: user, session: session),
      );
    } on ApiFailure catch (failure) {
      state = AsyncValue<AuthState>.data(
        Unauthenticated(
          message: failure.message,
          fieldErrors: failure.fieldErrors,
        ),
      );
    } catch (e, st) {
      state = AsyncValue<AuthState>.error(_repository.mapError(e), st);
    }
  }

  Future<void> logout() async {
    state = const AsyncValue<AuthState>.loading();
    try {
      await _repository.logout();
    } finally {
      state = const AsyncValue<AuthState>.data(Unauthenticated());
    }
  }

  void clearFormError() {
    final AuthState? current = state.value;
    if (current is Unauthenticated) {
      state = AsyncValue<AuthState>.data(
        Unauthenticated(fieldErrors: current.fieldErrors),
      );
    }
  }
}

final AsyncNotifierProvider<AuthController, AuthState> authStateProvider =
    AsyncNotifierProvider<AuthController, AuthState>(AuthController.new);
