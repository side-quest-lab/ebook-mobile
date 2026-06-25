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
import 'package:e_book_library/features/auth/domain/entities/auth_session.dart';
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
    when(
      () => storage.read(key: any(named: 'key')),
    ).thenAnswer((_) async => null);
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((_) async {});
    when(() => storage.delete(key: any(named: 'key'))).thenAnswer((_) async {});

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

  test('login stores tokens and returns user', () async {
    final _Adapter adapter = _Adapter((RequestOptions options) async {
      calls.add(options);
      if (options.path == ApiConstants.login) {
        return _envelope(<String, dynamic>{
          'access_token': 'a',
          'refresh_token': 'r',
          'token_type': 'Bearer',
          'expires_in': 300,
          'refresh_expires_in': 1200,
        });
      }
      if (options.path == ApiConstants.me) {
        return _envelope(<String, dynamic>{
          'id': 'u-1',
          'first_name': 'Jane',
          'last_name': 'Doe',
          'email': 'jane@example.com',
          'tier': 'PREMIUM',
        });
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
      calls.map((c) => c.path).toList(),
      containsAllInOrder(<String>[ApiConstants.login, ApiConstants.me]),
    );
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
    when(() => storage.read(key: 'refresh_token')).thenAnswer((_) async => 'r');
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

  test('register stores tokens in one round-trip and returns session', () async {
    final _Adapter adapter = _Adapter((RequestOptions options) async {
      calls.add(options);
      if (options.path == ApiConstants.register) {
        return _envelope(<String, dynamic>{
          'access_token': 'a',
          'refresh_token': 'r',
          'token_type': 'Bearer',
          'expires_in': 300,
          'refresh_expires_in': 1200,
        });
      }
      return _envelope(<String, dynamic>{});
    });
    dio.raw.httpClientAdapter = adapter;

    final AuthSession session = await repo.register(
      firstName: 'Jane',
      lastName: 'Doe',
      email: 'jane@example.com',
      password: 'secret123',
    );

    expect(session.accessToken, 'a');
    expect(session.refreshToken, 'r');
    expect(
      calls.where((RequestOptions c) => c.path == ApiConstants.register).length,
      1,
    );
    expect(
      calls.where((RequestOptions c) => c.path == ApiConstants.login),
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
}
