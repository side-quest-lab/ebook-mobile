import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:e_book_library/config/app_config.dart';
import 'package:e_book_library/config/env.dart';
import 'package:e_book_library/core/constants/api_constants.dart';
import 'package:e_book_library/core/network/api_error.dart';
import 'package:e_book_library/core/network/dio_client.dart';
import 'package:e_book_library/core/storage/secure_token_store.dart';
import 'package:e_book_library/features/borrow/data/borrow_api.dart';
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
  late BorrowApi api;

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
    api = BorrowApi(dio);
  });

  test('getBorrow hits /api/borrows/{id} and parses payload', () async {
    final List<RequestOptions> calls = <RequestOptions>[];
    dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
      calls.add(options);
      return _envelope(<String, dynamic>{
        'id': 'bw-1',
        'bookId': 'b-1',
        'bookTitle': 'The Trial',
        'bookAuthor': 'Kafka',
        'formatType': 'digital',
        'status': 'active',
        'borrowedAt': '2026-06-01T00:00:00Z',
        'dueDate': '2026-06-15T00:00:00Z',
        'renewalCount': 0,
        'maxRenewals': 2,
      });
    });

    final result = await api.getBorrow('bw-1');

    expect(calls, hasLength(1));
    expect(calls.first.method, 'GET');
    expect(calls.first.path, ApiConstants.borrowById('bw-1'));
    expect(result.data, isNotNull);
    expect(result.data!.id, 'bw-1');
    expect(result.data!.bookId, 'b-1');
    expect(result.data!.bookTitle, 'The Trial');
    expect(result.data!.bookAuthor, 'Kafka');
    expect(result.data!.status, 'active');
    expect(result.data!.maxRenewals, 2);
  });

  test('getBorrow surfaces ApiFailure on NOT_FOUND', () async {
    dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
      return _envelope(
        <String, dynamic>{},
        code: 'NOT_FOUND',
        message: 'Borrow not found',
      );
    });

    await expectLater(
      api.getBorrow('missing'),
      throwsA(
        isA<ApiFailure>().having(
          (ApiFailure f) => f.code,
          'code',
          'NOT_FOUND',
        ),
      ),
    );
  });
}