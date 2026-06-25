import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:e_book_library/config/app_config.dart';
import 'package:e_book_library/config/env.dart';
import 'package:e_book_library/core/network/api_error.dart';
import 'package:e_book_library/core/network/dio_client.dart';
import 'package:e_book_library/core/storage/secure_token_store.dart';
import 'package:e_book_library/features/profile/data/profile_api.dart';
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
  late ProfileApi api;

  setUp(() {
    storage = _MockSecureStorage();
    when(() => storage.read(key: any(named: 'key')))
        .thenAnswer((_) async => null);
    when(() => storage.write(
          key: any(named: 'key'),
          value: any(named: 'value'),
        )).thenAnswer((_) async {});

    final SecureTokenStore store = SecureTokenStore(storage: storage);
    const AppConfig config = AppConfig(
      env: AppEnv.dev,
      apiBaseUrl: 'http://localhost:8000',
      presignedHostAllowlist: <String>[],
    );
    dio = DioClient(config: config, tokenStore: store);
    api = ProfileApi(dio);
  });

  test('parses favoriteGenres as a JSON array', () async {
    dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
      return _envelope(<String, dynamic>{
        'id': 'u-1',
        'firstName': 'Jane',
        'lastName': 'Doe',
        'email': 'jane@example.com',
        'favoriteGenres': <String>['fiction', 'mystery'],
      });
    });

    final result = await api.getProfile();

    expect(result.data!.favoriteGenres, <String>['fiction', 'mystery']);
  });

  test('rejects favoriteGenres when it is a comma-string', () async {
    dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
      return _envelope(<String, dynamic>{
        'id': 'u-1',
        'firstName': 'Jane',
        'lastName': 'Doe',
        'email': 'jane@example.com',
        'favoriteGenres': 'fiction,mystery',
      });
    });

    await expectLater(
      api.getProfile(),
      throwsA(
        isA<ApiFailure>()
            .having((ApiFailure f) => f.code, 'code', 'VALIDATION_ERROR'),
      ),
    );
  });

  test('rejects favoriteGenres when the field is missing', () async {
    dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
      return _envelope(<String, dynamic>{
        'id': 'u-1',
        'firstName': 'Jane',
        'lastName': 'Doe',
        'email': 'jane@example.com',
      });
    });

    await expectLater(
      api.getProfile(),
      throwsA(
        isA<ApiFailure>()
            .having((ApiFailure f) => f.code, 'code', 'VALIDATION_ERROR'),
      ),
    );
  });
}