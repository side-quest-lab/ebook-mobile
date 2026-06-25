import 'dart:developer' as developer;

import 'package:dio/dio.dart';

import '../../config/app_config.dart';
import '../constants/app_constants.dart';
import '../storage/secure_token_store.dart';
import 'api_envelope.dart';
import 'api_error.dart';
import 'auth_interceptor.dart';

class DioClient {
  DioClient({required AppConfig config, required SecureTokenStore tokenStore})
    : _config = config,
      _tokenStore = tokenStore {
    _dio = Dio(
      BaseOptions(
        baseUrl: _config.apiBaseUrl,
        connectTimeout: AppConstants.networkConnectTimeout,
        receiveTimeout: AppConstants.requestTimeout,
        sendTimeout: AppConstants.requestTimeout,
        headers: <String, String>{
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        responseType: ResponseType.json,
      ),
    );
    _authInterceptor = AuthInterceptor(tokenStore: _tokenStore);
    _dio.interceptors.add(_authInterceptor);
    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        responseHeader: false,
        requestHeader: false,
        error: true,
        logPrint: (Object object) =>
            developer.log(object.toString(), name: 'dio'),
      ),
    );
  }

  final AppConfig _config;
  final SecureTokenStore _tokenStore;
  late final Dio _dio;
  late final AuthInterceptor _authInterceptor;

  Dio get raw => _dio;
  AppConfig get config => _config;
  AuthInterceptor get authInterceptor => _authInterceptor;

  /// Parses the JSON envelope. Throws [ApiFailure] on non-success codes.
  ApiEnvelope<T> parse<T>(
    Response<dynamic> response,
    T Function(dynamic raw) parseData,
  ) {
    final dynamic body = response.data;
    if (body is! Map<String, dynamic>) {
      throw const UnknownFailure(message: 'Malformed response body');
    }
    final String? code = (body['status'] as Map?)?['code'] as String?;
    final ApiEnvelope<dynamic> rawEnvelope = ApiEnvelope<dynamic>.fromJson(
      body,
      (dynamic raw) => raw,
    );
    if (code != 'SUCCESS') {
      throw _failureFromEnvelope(rawEnvelope);
    }
    final ApiEnvelope<T> envelope = ApiEnvelope<T>.fromJson(body, parseData);
    return envelope;
  }

  /// Sends a request and returns the parsed envelope.
  Future<ApiEnvelope<T>> send<T>(
    Future<Response<dynamic>> Function() perform, {
    required T Function(dynamic raw) parseData,
  }) async {
    try {
      final Response<dynamic> response = await perform();
      return parse<T>(response, parseData);
    } on DioException catch (e) {
      throw _dioExceptionToFailure(e);
    }
  }

  ApiFailure _failureFromEnvelope(ApiEnvelope<dynamic> envelope) {
    final Map<String, String> fields = <String, String>{};
    final dynamic data = envelope.data;
    if (data is Map) {
      data.forEach((dynamic key, dynamic value) {
        if (value is String) {
          fields[key.toString()] = value;
        } else if (value is List && value.isNotEmpty) {
          fields[key.toString()] = value.first.toString();
        }
      });
    }
    return ApiFailure(
      code: envelope.status.code,
      message: envelope.status.message,
      fieldErrors: fields,
    );
  }

  ApiFailure _dioExceptionToFailure(DioException e) {
    final dynamic body = e.response?.data;
    if (body is Map<String, dynamic>) {
      final ApiEnvelope<dynamic> envelope = ApiEnvelope<dynamic>.fromJson(
        body,
        (dynamic raw) => raw,
      );
      return _failureFromEnvelope(envelope);
    }
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkFailure(message: 'Request timed out');
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      case DioExceptionType.cancel:
        return const ApiFailure(code: 'CANCELED', message: 'Request canceled');
      case DioExceptionType.badCertificate:
      case DioExceptionType.badResponse:
      case DioExceptionType.unknown:
        final Object? inner = e.error;
        if (inner is ApiFailure) return inner;
        return UnknownFailure(message: e.message ?? 'Unexpected error');
    }
  }
}
