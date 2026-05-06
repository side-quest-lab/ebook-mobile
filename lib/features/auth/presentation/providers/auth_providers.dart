import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:e_book_library/core/network/dio_client.dart';
import 'package:e_book_library/features/auth/data/auth_api_service.dart';
import 'package:e_book_library/features/auth/data/auth_repository.dart';
import 'package:e_book_library/features/auth/data/token_storage.dart';
import 'package:e_book_library/features/auth/domain/auth_state.dart';

part 'auth_providers.g.dart';

@riverpod
FlutterSecureStorage secureStorage(Ref ref) => const FlutterSecureStorage();

@riverpod
SharedPreferences sharedPreferences(Ref ref) {
  throw UnimplementedError(
    'Initialize SharedPreferences in main() and override this provider.',
  );
}

@riverpod
TokenStorage tokenStorage(Ref ref) {
  return TokenStorage(
    secureStorage: ref.watch(secureStorageProvider),
    prefs: ref.watch(sharedPreferencesProvider),
  );
}

@riverpod
Dio dioClient(Ref ref) {
  final tokenStorage = ref.watch(tokenStorageProvider);
  return DioClient(tokenStorage: tokenStorage).dio;
}

@riverpod
AuthApiService authApiService(Ref ref) {
  return AuthApiService(dio: ref.watch(dioClientProvider));
}

@riverpod
AuthRepository authRepository(Ref ref) {
  return AuthRepository(
    apiService: ref.watch(authApiServiceProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
  );
}

@riverpod
class AuthNotifier extends _$AuthNotifier {
  @override
  Future<AuthState> build() async {
    return const AuthState.unauthenticated();
  }

  Future<void> checkAuth() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(authRepositoryProvider);
      final isAuth = await repo.isAuthenticated();
      if (!isAuth) {
        return const AuthState.unauthenticated();
      }
      final user = await repo.getCurrentUser();
      if (user != null) {
        return AuthState.authenticated(user);
      }
      return const AuthState.unauthenticated();
    });
  }

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(authRepositoryProvider);
      final user = await repo.login(email, password);
      return AuthState.authenticated(user);
    });
  }

  Future<void> register(
    String firstName,
    String lastName,
    String email,
    String password,
  ) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(authRepositoryProvider);
      final user = await repo.register(firstName, lastName, email, password);
      return AuthState.authenticated(user);
    });
  }

  Future<void> logout() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(authRepositoryProvider);
      await repo.logout();
      return const AuthState.unauthenticated();
    });
  }
}
