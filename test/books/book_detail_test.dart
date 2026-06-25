import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:e_book_library/config/app_config.dart';
import 'package:e_book_library/config/env.dart';
import 'package:e_book_library/core/network/dio_client.dart';
import 'package:e_book_library/core/storage/secure_token_store.dart';
import 'package:e_book_library/features/books/data/books_api.dart';
import 'package:e_book_library/features/books/domain/entities/book.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

Map<String, dynamic> _envelope(Map<String, dynamic> data) {
  return <String, dynamic>{
    'status': <String, dynamic>{
      'code': 'SUCCESS',
      'message': 'ok',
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
  late BooksApi api;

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
    api = BooksApi(dio);
  });

  test('parses summary + keyPoints inline from book detail', () async {
    dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
      return _envelope(<String, dynamic>{
        'id': 'b-1',
        'title': 'The Trial',
        'author': 'Kafka',
        'summary': 'A man is arrested and put on trial.',
        'keyPoints': <String>[
          'Bureaucratic absurdity',
          'Existential dread',
        ],
      });
    });

    final result = await api.detail('b-1');

    expect(result.data, isA<Book>());
    final Book book = result.data!;
    expect(book.summary, isNotNull);
    expect(book.summary, 'A man is arrested and put on trial.');
    expect(book.keyPoints, hasLength(2));
    expect(book.keyPoints, containsAll(<String>[
      'Bureaucratic absurdity',
      'Existential dread',
    ]));
  });

  test('summary and keyPoints default to null/empty when absent', () async {
    dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
      return _envelope(<String, dynamic>{
        'id': 'b-1',
        'title': 'The Trial',
        'author': 'Kafka',
      });
    });

    final result = await api.detail('b-1');

    final Book book = result.data!;
    expect(book.summary, isNull);
    expect(book.keyPoints, isEmpty);
  });
}