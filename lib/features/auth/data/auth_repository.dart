import 'package:e_book_library/features/auth/data/auth_api_service.dart';
import 'package:e_book_library/features/auth/data/models/login_request.dart';
import 'package:e_book_library/features/auth/data/models/refresh_request.dart';
import 'package:e_book_library/features/auth/data/models/register_request.dart';
import 'package:e_book_library/features/auth/data/models/token_response.dart';
import 'package:e_book_library/features/auth/data/models/user_response.dart';
import 'package:e_book_library/features/auth/data/token_storage.dart';
import 'package:e_book_library/features/auth/domain/auth_exceptions.dart';
import 'package:e_book_library/shared/domain/entities/entities.dart';

class AuthRepository {
  final AuthApiService _apiService;
  final TokenStorage _tokenStorage;

  AuthRepository({
    required AuthApiService apiService,
    required TokenStorage tokenStorage,
  }) : _apiService = apiService,
       _tokenStorage = tokenStorage;

  Future<User> login(String email, String password) async {
    final response = await _apiService.login(
      LoginRequest(email: email, password: password),
    );

    final tokens = response.data!;
    await _saveTokenResponse(tokens);

    final userResponse = await _apiService.getCurrentUser();
    return _mapUserResponse(userResponse.data!);
  }

  Future<User> register(
    String firstName,
    String lastName,
    String email,
    String password,
  ) async {
    final registerResponse = await _apiService.register(
      RegisterRequest(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
      ),
    );

    final loginResponse = await _apiService.login(
      LoginRequest(email: email, password: password),
    );

    final tokens = loginResponse.data!;
    await _saveTokenResponse(tokens);

    final userData = registerResponse.data!;
    await _tokenStorage.setUserId(userData.id);

    return _mapUserResponse(userData);
  }

  Future<void> refreshTokens() async {
    final refreshToken = await _tokenStorage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      throw const TokenExpiredException();
    }

    final response = await _apiService.refresh(
      RefreshRequest(refreshToken: refreshToken),
    );

    final tokens = response.data!;
    await _saveTokenResponse(tokens);
  }

  Future<void> logout() async {
    final refreshToken = await _tokenStorage.getRefreshToken();
    if (refreshToken != null && refreshToken.isNotEmpty) {
      try {
        await _apiService.logout(RefreshRequest(refreshToken: refreshToken));
      } catch (_) {}
    }
    await _tokenStorage.clearTokens();
    await _tokenStorage.clearUserId();
    await _tokenStorage.clearExpiry();
  }

  Future<User?> getCurrentUser() async {
    final token = await _tokenStorage.getAccessToken();
    if (token == null || token.isEmpty) {
      return null;
    }

    await _ensureValidToken();

    try {
      final response = await _apiService.getCurrentUser();
      final userData = response.data!;
      await _tokenStorage.setUserId(userData.id);
      return _mapUserResponse(userData);
    } on TokenExpiredException {
      await refreshTokens();
      final retry = await _apiService.getCurrentUser();
      return _mapUserResponse(retry.data!);
    } on InvalidCredentialsException {
      await _tokenStorage.clearTokens();
      await _tokenStorage.clearUserId();
      return null;
    }
  }

  Future<bool> isAuthenticated() async {
    final token = await _tokenStorage.getAccessToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> _saveTokenResponse(TokenResponse tokens) async {
    await _tokenStorage.saveTokens(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
    );
    await _tokenStorage.saveTokenExpiry(
      expiresIn: tokens.expiresIn,
      refreshExpiresIn: tokens.refreshExpiresIn,
    );
  }

  /// Proactively refresh the access token if it is near expiry.
  Future<void> _ensureValidToken() async {
    final isExpired = await _tokenStorage.isAccessTokenExpired();
    if (isExpired) {
      await refreshTokens();
    }
  }

  User _mapUserResponse(UserResponse response) {
    return User(
      id: response.id,
      firstName: response.firstName,
      lastName: response.lastName,
      email: response.email,
      avatarUrl: response.avatarUrl,
      tier: _parseTier(response.tier),
      joinDate: DateTime.now(),
    );
  }

  MembershipTier _parseTier(String tier) {
    switch (tier.toUpperCase()) {
      case 'PREMIUM':
        return MembershipTier.premium;
      case 'VIP':
        return MembershipTier.vip;
      default:
        return MembershipTier.free;
    }
  }
}
