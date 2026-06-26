import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:e_book_library/config/app_config.dart';
import 'package:e_book_library/config/env.dart';
import 'package:e_book_library/core/constants/api_constants.dart';
import 'package:e_book_library/core/network/api_error.dart';
import 'package:e_book_library/core/network/dio_client.dart';
import 'package:e_book_library/core/storage/secure_token_store.dart';
import 'package:e_book_library/features/auth/data/auth_repository_impl.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

Map<String, dynamic> _envelope(
  Map<String, dynamic> data, {
  String code = 'SUCCESS',
  String message = 'ok',
}) {
  return <String, dynamic>{
    'status': <String, dynamic>{
      'code': code,
      'message': message,
      'request_id': 'req-1',
      'request_time': 0,
    },
    'data': data,
  };
}

Map<String, dynamic> _authEnvelope({
  String firstName = 'Jane',
  String lastName = 'Doe',
  String email = 'jane@example.com',
  String tier = 'PREMIUM',
  String id = 'u-1',
  String accessToken = 'a',
  String refreshToken = 'r',
}) {
  return <String, dynamic>{
    'tokens': <String, dynamic>{
      'access_token': accessToken,
      'refresh_token': refreshToken,
      'token_type': 'Bearer',
      'expires_in': 300,
      'refresh_expires_in': 1200,
    },
    'user': <String, dynamic>{
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'tier': tier,
    },
  };
}

class _Adapter implements HttpClientAdapter {
  _Adapter(this._handler);

  final Future<Map<String, dynamic>> Function(RequestOptions options) _handler;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<dynamic>? cancelFuture,
  ) async {
    final Map<String, dynamic> body = await _handler(options);
    final Uint8List bytes = Uint8List.fromList(utf8.encode(jsonEncode(body)));
    return ResponseBody.fromBytes(
      bytes,
      200,
      headers: <String, List<String>>{
        'content-type': <String>['application/json'],
      },
    );
  }
}

void main() {
  setUpAll(() {
    registerFallbackValue(<String, String>{});
  });

  late _MockSecureStorage storage;
  late DioClient dio;
  late AuthRepositoryImpl repo;
  late List<RequestOptions> calls;

  setUp(() {
    storage = _MockSecureStorage();
    when(() => storage.read(key: any(named: 'key')))
        .thenAnswer((_) async => null);
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((_) async {});
    when(() => storage.delete(key: any(named: 'key')))
        .thenAnswer((_) async {});

    calls = <RequestOptions>[];
    final SecureTokenStore store = SecureTokenStore(storage: storage);
    const AppConfig config = AppConfig(
      env: AppEnv.dev,
      apiBaseUrl: 'http://localhost:8000',
      presignedHostAllowlist: <String>[],
    );
    dio = DioClient(config: config, tokenStore: store);
    repo = AuthRepositoryImpl(dioClient: dio, tokenStore: store);
  });

  test('login parses {tokens, user} and returns both without /me', () async {
    final _Adapter adapter = _Adapter((RequestOptions options) async {
      calls.add(options);
      if (options.path == ApiConstants.login) {
        return _envelope(_authEnvelope());
      }
      return _envelope(<String, dynamic>{});
    });
    dio.raw.httpClientAdapter = adapter;

    final result = await repo.login(
      email: 'jane@example.com',
      password: 'secret123',
    );

    expect(result.user.email, 'jane@example.com');
    expect(result.user.tier.name, 'premium');
    expect(result.session.accessToken, 'a');
    expect(
      calls.map((RequestOptions c) => c.path).toList(),
      <String>[ApiConstants.login],
    );
    verify(() => storage.write(key: 'access_token', value: 'a')).called(1);
    verify(() => storage.write(key: 'refresh_token', value: 'r')).called(1);
  });

  test('login surfaces VALIDATION_ERROR field errors', () async {
    dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
      if (options.path == ApiConstants.login) {
        return _envelope(
          <String, dynamic>{'email': 'Email is required'},
          code: 'VALIDATION_ERROR',
          message: 'Validation failed',
        );
      }
      return _envelope(<String, dynamic>{});
    });

    expect(
      () => repo.login(email: '', password: 'secret123'),
      throwsA(
        isA<ApiFailure>()
            .having((ApiFailure f) => f.code, 'code', 'VALIDATION_ERROR')
            .having(
              (ApiFailure f) => f.fieldErrors['email'],
              'email field',
              'Email is required',
            ),
      ),
    );
  });

  test('logout clears tokens even when API call fails', () async {
    when(() => storage.read(key: 'refresh_token'))
        .thenAnswer((_) async => 'r');
    dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      );
    });

    await repo.logout();

    verify(() => storage.delete(key: 'access_token')).called(1);
    verify(() => storage.delete(key: 'refresh_token')).called(1);
  });

  test('register returns AuthResult in one round-trip without /login or /me',
      () async {
    final _Adapter adapter = _Adapter((RequestOptions options) async {
      calls.add(options);
      if (options.path == ApiConstants.register) {
        return _envelope(_authEnvelope());
      }
      return _envelope(<String, dynamic>{});
    });
    dio.raw.httpClientAdapter = adapter;

    final result = await repo.register(
      firstName: 'Jane',
      lastName: 'Doe',
      email: 'jane@example.com',
      password: 'secret123',
    );

    expect(result.session.accessToken, 'a');
    expect(result.session.refreshToken, 'r');
    expect(result.user.email, 'jane@example.com');
    expect(
      calls.where((RequestOptions c) => c.path == ApiConstants.register).length,
      1,
    );
    expect(
      calls.where((RequestOptions c) => c.path == ApiConstants.login),
      isEmpty,
    );
    expect(
      calls.where((RequestOptions c) => c.path == ApiConstants.me),
      isEmpty,
    );
    verify(() => storage.write(key: 'access_token', value: 'a')).called(1);
    verify(() => storage.write(key: 'refresh_token', value: 'r')).called(1);
  });

  test('register surfaces VALIDATION_ERROR field errors', () async {
    dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
      if (options.path == ApiConstants.register) {
        return _envelope(
          <String, dynamic>{'email': 'Email is required'},
          code: 'VALIDATION_ERROR',
          message: 'Validation failed',
        );
      }
      return _envelope(<String, dynamic>{});
    });

    await expectLater(
      repo.register(
        firstName: 'Jane',
        lastName: 'Doe',
        email: '',
        password: 'secret123',
      ),
      throwsA(
        isA<ApiFailure>()
            .having((ApiFailure f) => f.code, 'code', 'VALIDATION_ERROR')
            .having(
              (ApiFailure f) => f.fieldErrors['email'],
              'email field',
              'Email is required',
            ),
      ),
    );
  });

  test('forgotPassword posts email to /api/auth/forgot-password', () async {
    final List<RequestOptions> calls = <RequestOptions>[];
    dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
      calls.add(options);
      return _envelope(<String, dynamic>{});
    });

    await repo.forgotPassword('jane@example.com');

    expect(calls, hasLength(1));
    expect(calls.first.method, 'POST');
    expect(calls.first.path, ApiConstants.forgotPassword);
    expect(calls.first.data, <String, dynamic>{'email': 'jane@example.com'});
  });

  test('resetPassword posts token + newPassword to /api/auth/reset-password',
      () async {
    final List<RequestOptions> calls = <RequestOptions>[];
    dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
      calls.add(options);
      return _envelope(<String, dynamic>{});
    });

    await repo.resetPassword(token: 'tok-1', newPassword: 'new-secret-123');

    expect(calls, hasLength(1));
    expect(calls.first.method, 'POST');
    expect(calls.first.path, ApiConstants.resetPassword);
    expect(calls.first.data, <String, dynamic>{
      'token': 'tok-1',
      'newPassword': 'new-secret-123',
    });
  });

  test('changePassword posts oldPassword + newPassword to /api/auth/change-password',
      () async {
    final List<RequestOptions> calls = <RequestOptions>[];
    dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
      calls.add(options);
      return _envelope(<String, dynamic>{});
    });

    await repo.changePassword(
      oldPassword: 'old-secret-123',
      newPassword: 'new-secret-456',
    );

    expect(calls, hasLength(1));
    expect(calls.first.method, 'POST');
    expect(calls.first.path, ApiConstants.changePassword);
    expect(calls.first.data, <String, dynamic>{
      'oldPassword': 'old-secret-123',
      'newPassword': 'new-secret-456',
    });
  });

  test('changePassword surfaces VALIDATION_ERROR field errors', () async {
    dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
      if (options.path == ApiConstants.changePassword) {
        return _envelope(
          <String, dynamic>{'oldPassword': 'Old password is incorrect'},
          code: 'VALIDATION_ERROR',
          message: 'Validation failed',
        );
      }
      return _envelope(<String, dynamic>{});
    });

    await expectLater(
      repo.changePassword(oldPassword: 'wrong', newPassword: 'new-secret-456'),
      throwsA(
        isA<ApiFailure>()
            .having((ApiFailure f) => f.code, 'code', 'VALIDATION_ERROR')
            .having(
              (ApiFailure f) => f.fieldErrors['oldPassword'],
              'oldPassword field',
              'Old password is incorrect',
            ),
      ),
    );
  });

  test('verifyEmail posts token to /api/auth/verify-email', () async {
    final List<RequestOptions> calls = <RequestOptions>[];
    dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
      calls.add(options);
      return _envelope(<String, dynamic>{});
    });

    await repo.verifyEmail('verify-tok-1');

    expect(calls, hasLength(1));
    expect(calls.first.method, 'POST');
    expect(calls.first.path, ApiConstants.verifyEmail);
    expect(calls.first.data, <String, dynamic>{'token': 'verify-tok-1'});
  });

  test('resendVerification POSTs to /api/auth/resend-verification with no body',
      () async {
    final List<RequestOptions> calls = <RequestOptions>[];
    dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
      calls.add(options);
      return _envelope(<String, dynamic>{});
    });

    await repo.resendVerification();

    expect(calls, hasLength(1));
    expect(calls.first.method, 'POST');
    expect(calls.first.path, ApiConstants.resendVerification);
  });
}