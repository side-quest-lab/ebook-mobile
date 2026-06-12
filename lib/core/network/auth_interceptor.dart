import 'package:dio/dio.dart';

import '../constants/app_constants.dart';
import '../storage/secure_token_store.dart';
import 'api_error.dart';

typedef TokenRefresher = Future<bool> Function();

class AuthInterceptor extends Interceptor {
  AuthInterceptor({required SecureTokenStore tokenStore})
    : _tokenStore = tokenStore;

  final SecureTokenStore _tokenStore;
  TokenRefresher? _refresher;
  bool _refreshing = false;

  void attachRefresher(TokenRefresher refresher) {
    _refresher = refresher;
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final String? token = await _tokenStore.readAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) async {
    final dynamic data = response.data;
    if (data is Map<String, dynamic>) {
      final Map<String, dynamic>? status =
          data['status'] as Map<String, dynamic>?;
      final String? code = status?['code'] as String?;
      if (code == 'UNAUTHORIZED') {
        final bool refreshed = await _tryRefresh();
        if (refreshed) {
          final RequestOptions retryOptions = response.requestOptions;
          final Dio dio = Dio(
            BaseOptions(
              baseUrl: retryOptions.baseUrl,
              connectTimeout: AppConstants.networkConnectTimeout,
              receiveTimeout: AppConstants.requestTimeout,
            ),
          );
          try {
            final String? token = await _tokenStore.readAccessToken();
            if (token != null) {
              retryOptions.headers['Authorization'] = 'Bearer $token';
            }
            final Response<dynamic> retried = await dio.fetch<dynamic>(
              retryOptions,
            );
            return handler.resolve(retried);
          } on DioException catch (e) {
            return handler.reject(e);
          }
        }
        return handler.reject(
          DioException(
            requestOptions: response.requestOptions,
            response: response,
            type: DioExceptionType.badResponse,
            error: const ApiFailure(
              code: 'UNAUTHORIZED',
              message: 'Session expired',
            ),
          ),
        );
      }
    }
    handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final Object? error = err.error;
    if (error is ApiFailure && error.isUnauthorized) {
      await _tokenStore.clear();
    }
    handler.next(err);
  }

  Future<bool> _tryRefresh() async {
    if (_refreshing) return false;
    final TokenRefresher? refresher = _refresher;
    if (refresher == null) return false;
    _refreshing = true;
    try {
      return await refresher();
    } finally {
      _refreshing = false;
    }
  }
}
