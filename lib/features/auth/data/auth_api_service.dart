import 'package:dio/dio.dart';
import 'package:e_book_library/core/constants/api_status_codes.dart';
import 'package:e_book_library/core/constants/app_constants.dart';
import 'package:e_book_library/features/auth/data/models/api_response.dart';
import 'package:e_book_library/features/auth/data/models/login_request.dart';
import 'package:e_book_library/features/auth/data/models/register_request.dart';
import 'package:e_book_library/features/auth/data/models/refresh_request.dart';
import 'package:e_book_library/features/auth/data/models/token_response.dart';
import 'package:e_book_library/features/auth/data/models/user_response.dart';
import 'package:e_book_library/features/auth/domain/auth_exceptions.dart';

class AuthApiService {
  final Dio _dio;

  const AuthApiService({required Dio dio}) : _dio = dio;

  Future<ApiResponse<TokenResponse>> login(LoginRequest request) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConstants.login,
        data: request.toJson(),
      );
      return _parseResponse(response.data, TokenResponse.fromJson);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<ApiResponse<UserResponse>> register(RegisterRequest request) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConstants.register,
        data: request.toJson(),
      );
      return _parseResponse(response.data, UserResponse.fromJson);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<ApiResponse<TokenResponse>> refresh(RefreshRequest request) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConstants.refreshToken,
        data: request.toJson(),
      );
      return _parseResponse(response.data, TokenResponse.fromJson);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<ApiResponse<void>> logout(RefreshRequest request) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConstants.logout,
        data: request.toJson(),
      );
      return _parseResponse<void>(response.data, null);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<ApiResponse<UserResponse>> getCurrentUser() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(ApiConstants.me);
      return _parseResponse(response.data, UserResponse.fromJson);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  ApiResponse<T> _parseResponse<T>(
    Map<String, dynamic>? data,
    T Function(dynamic)? parser,
  ) {
    if (data == null) {
      throw const NetworkException('Empty response from server');
    }

    final apiResponse = ApiResponse<T>.fromJson(data, parser);

    final code = apiResponse.status.code;
    if (code == ApiStatusCodes.success) {
      return apiResponse;
    }

    final message = apiResponse.status.message;

    switch (code) {
      case ApiStatusCodes.unauthorized:
        throw InvalidCredentialsException(message);
      case ApiStatusCodes.validationError:
        throw EmailAlreadyExistsException(message);
      case ApiStatusCodes.tokenExpired:
        throw TokenExpiredException(message);
      default:
        throw AuthException(message, code: code);
    }
  }

  AuthException _mapDioError(DioException error) {
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return const NetworkException();
    }

    final responseData = error.response?.data as Map<String, dynamic>?;
    if (responseData != null) {
      try {
        final apiResponse = ApiResponse<dynamic>.fromJson(responseData, null);
        final code = apiResponse.status.code;
        final message = apiResponse.status.message;

        switch (code) {
          case ApiStatusCodes.unauthorized:
            return InvalidCredentialsException(message);
          case ApiStatusCodes.validationError:
            return EmailAlreadyExistsException(message);
          case ApiStatusCodes.tokenExpired:
            return TokenExpiredException(message);
          default:
            return AuthException(message, code: code);
        }
      } catch (_) {}
    }

    return NetworkException(
      error.message ?? 'Network error. Please check your connection.',
    );
  }
}
