import 'package:dio/dio.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_envelope.dart';
import '../../../core/network/api_error.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/secure_token_store.dart';
import '../domain/auth_repository.dart';
import '../domain/entities/auth_response.dart';
import '../domain/entities/auth_session.dart';
import '../domain/entities/user.dart';

class AuthApi {
  AuthApi(this._dio);

  final DioClient _dio;

  Future<ApiEnvelope<AuthResponse>> login(String email, String password) {
    return _dio.send<AuthResponse>(
      () => _dio.raw.post<dynamic>(
        ApiConstants.login,
        data: <String, dynamic>{'email': email, 'password': password},
      ),
      parseData: (dynamic raw) =>
          AuthResponse.fromJson((raw as Map).cast<String, dynamic>()),
    );
  }

  Future<ApiEnvelope<AuthResponse>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) {
    return _dio.send<AuthResponse>(
      () => _dio.raw.post<dynamic>(
        ApiConstants.register,
        data: <String, dynamic>{
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
          'password': password,
        },
      ),
      parseData: (dynamic raw) =>
          AuthResponse.fromJson((raw as Map).cast<String, dynamic>()),
    );
  }

  Future<ApiEnvelope<AuthSession>> refresh(String refreshToken) {
    return _dio.send<AuthSession>(
      () => _dio.raw.post<dynamic>(
        ApiConstants.refresh,
        data: <String, dynamic>{'refresh_token': refreshToken},
      ),
      parseData: (dynamic raw) =>
          AuthSession.fromJson((raw as Map).cast<String, dynamic>()),
    );
  }

  Future<ApiEnvelope<User>> me() {
    return _dio.send<User>(
      () => _dio.raw.get<dynamic>(ApiConstants.me),
      parseData: (dynamic raw) =>
          User.fromJson((raw as Map).cast<String, dynamic>()),
    );
  }

  Future<ApiEnvelope<void>> logout(String refreshToken) {
    return _dio.send<void>(
      () => _dio.raw.post<dynamic>(
        ApiConstants.logout,
        data: <String, dynamic>{'refresh_token': refreshToken},
      ),
      parseData: (_) {},
    );
  }

  Future<ApiEnvelope<void>> forgotPassword(String email) {
    return _dio.send<void>(
      () => _dio.raw.post<dynamic>(
        ApiConstants.forgotPassword,
        data: <String, dynamic>{'email': email},
      ),
      parseData: (_) {},
    );
  }

  Future<ApiEnvelope<void>> resetPassword({
    required String token,
    required String newPassword,
  }) {
    return _dio.send<void>(
      () => _dio.raw.post<dynamic>(
        ApiConstants.resetPassword,
        data: <String, dynamic>{
          'token': token,
          'newPassword': newPassword,
        },
      ),
      parseData: (_) {},
    );
  }

  Future<ApiEnvelope<void>> changePassword({
    required String oldPassword,
    required String newPassword,
  }) {
    return _dio.send<void>(
      () => _dio.raw.post<dynamic>(
        ApiConstants.changePassword,
        data: <String, dynamic>{
          'oldPassword': oldPassword,
          'newPassword': newPassword,
        },
      ),
      parseData: (_) {},
    );
  }

  Future<ApiEnvelope<void>> verifyEmail(String token) {
    return _dio.send<void>(
      () => _dio.raw.post<dynamic>(
        ApiConstants.verifyEmail,
        data: <String, dynamic>{'token': token},
      ),
      parseData: (_) {},
    );
  }

  Future<ApiEnvelope<void>> resendVerification() {
    return _dio.send<void>(
      () => _dio.raw.post<dynamic>(ApiConstants.resendVerification),
      parseData: (_) {},
    );
  }
}

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required DioClient dioClient,
    required SecureTokenStore tokenStore,
  }) : _api = AuthApi(dioClient),
       _tokenStore = tokenStore;

  final AuthApi _api;
  final SecureTokenStore _tokenStore;

  @override
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final ApiEnvelope<AuthResponse> envelope = await _api.login(email, password);
    final AuthResponse response = envelope.data!;
    await _tokenStore.writeTokens(
      accessToken: response.tokens.accessToken,
      accessExpiresIn: response.tokens.expiresIn,
      refreshToken: response.tokens.refreshToken,
      refreshExpiresIn: response.tokens.refreshExpiresIn,
    );
    return (user: response.user, session: response.tokens);
  }

  @override
  Future<AuthResult> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final ApiEnvelope<AuthResponse> envelope = await _api.register(
      firstName: firstName,
      lastName: lastName,
      email: email,
      password: password,
    );
    final AuthResponse response = envelope.data!;
    await _tokenStore.writeTokens(
      accessToken: response.tokens.accessToken,
      accessExpiresIn: response.tokens.expiresIn,
      refreshToken: response.tokens.refreshToken,
      refreshExpiresIn: response.tokens.refreshExpiresIn,
    );
    return (user: response.user, session: response.tokens);
  }

  @override
  Future<AuthSession> refresh() async {
    final String? refreshToken = await _tokenStore.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      throw const ApiFailure(code: 'UNAUTHORIZED', message: 'No refresh token');
    }
    final ApiEnvelope<AuthSession> envelope = await _api.refresh(refreshToken);
    final AuthSession session = envelope.data!;
    await _tokenStore.writeTokens(
      accessToken: session.accessToken,
      accessExpiresIn: session.expiresIn,
      refreshToken: session.refreshToken,
      refreshExpiresIn: session.refreshExpiresIn,
    );
    return session;
  }

  @override
  Future<User> me() async {
    final ApiEnvelope<User> envelope = await _api.me();
    return envelope.data!;
  }

  @override
  Future<void> logout() async {
    final String? refreshToken = await _tokenStore.readRefreshToken();
    try {
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await _api.logout(refreshToken);
      }
    } on Object {
      // Best-effort; always clear local tokens.
    } finally {
      await _tokenStore.clear();
    }
  }

  @override
  Future<void> forgotPassword(String email) async {
    await _api.forgotPassword(email);
  }

  @override
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    await _api.resetPassword(token: token, newPassword: newPassword);
  }

  @override
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    await _api.changePassword(
      oldPassword: oldPassword,
      newPassword: newPassword,
    );
  }

  @override
  Future<void> verifyEmail(String token) async {
    await _api.verifyEmail(token);
  }

  @override
  Future<void> resendVerification() async {
    await _api.resendVerification();
  }

  @override
  Future<bool> tryRestoreSession() async {
    if (!await _tokenStore.hasRefreshToken()) return false;
    try {
      await refresh();
      await me();
      return true;
    } on DioException catch (e) {
      if (e.error is ApiFailure) {
        await _tokenStore.clear();
      }
      return false;
    } on ApiFailure {
      await _tokenStore.clear();
      return false;
    }
  }

  @override
  ApiFailure mapError(Object error) {
    if (error is ApiFailure) return error;
    if (error is DioException && error.error is ApiFailure) {
      return error.error! as ApiFailure;
    }
    return UnknownFailure(message: error.toString());
  }
}
