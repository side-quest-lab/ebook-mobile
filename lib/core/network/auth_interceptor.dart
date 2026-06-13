import 'dart:async';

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

  Completer<bool>? _refreshCompleter;
  final List<RequestOptions> _pendingRetries = <RequestOptions>[];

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
    final RequestOptions original = response.requestOptions;
    if (_isAuthEndpoint(original.path)) {
      handler.next(response);
      return;
    }

    final dynamic data = response.data;
    if (data is! Map<String, dynamic> ||
        (data['status'] as Map?)?['code'] != 'UNAUTHORIZED') {
      handler.next(response);
      return;
    }
    final bool refreshed = await _refresh();
    if (!refreshed) {
      return handler.reject(
        DioException(
          requestOptions: original,
          response: response,
          type: DioExceptionType.badResponse,
          error: const ApiFailure(
            code: 'UNAUTHORIZED',
            message: 'Session expired',
          ),
        ),
      );
    }

    _pendingRetries.add(original);
    try {
      final String? newToken = await _tokenStore.readAccessToken();
      if (newToken != null) {
        original.headers['Authorization'] = 'Bearer $newToken';
      }
      final Response<dynamic> retried = await _retry(original);
      return handler.resolve(retried);
    } on DioException catch (e) {
      if (e.error is ApiFailure &&
          (e.error as ApiFailure).isUnauthorized) {
        await _tokenStore.clear();
      }
      return handler.reject(e);
    } finally {
      _pendingRetries.remove(original);
    }
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final Object? error = err.error;
    if (error is ApiFailure &&
        error.isUnauthorized &&
        !_isAuthEndpoint(err.requestOptions.path)) {
      final bool isRetry = _pendingRetries.contains(err.requestOptions);
      if (!isRetry) {
        await _tokenStore.clear();
      }
    }
    handler.next(err);
  }

  Future<bool> _refresh() {
    final Completer<bool>? existing = _refreshCompleter;
    if (existing != null) {
      return existing.future;
    }
    final TokenRefresher? refresher = _refresher;
    if (refresher == null) {
      return Future<bool>.value(false);
    }
    final Completer<bool> completer = Completer<bool>();
    _refreshCompleter = completer;
    refresher().then(
      (bool ok) {
        completer.complete(ok);
        _refreshCompleter = null;
      },
      onError: (Object e, StackTrace st) {
        completer.complete(false);
        _refreshCompleter = null;
      },
    );
    return completer.future;
  }

  Future<Response<dynamic>> _retry(RequestOptions options) {
    final Dio dio = Dio(
      BaseOptions(
        baseUrl: options.baseUrl,
        connectTimeout: AppConstants.networkConnectTimeout,
        receiveTimeout: AppConstants.requestTimeout,
      ),
    );
    return dio.fetch<dynamic>(options);
  }

  bool _isAuthEndpoint(String path) {
    return path.contains('/api/auth/login') ||
        path.contains('/api/auth/register') ||
        path.contains('/api/auth/refresh') ||
        path.contains('/api/auth/logout');
  }
}
