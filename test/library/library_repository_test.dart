import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:e_book_library/config/app_config.dart';
import 'package:e_book_library/config/env.dart';
import 'package:e_book_library/core/constants/api_constants.dart';
import 'package:e_book_library/core/network/api_error.dart';
import 'package:e_book_library/core/network/dio_client.dart';
import 'package:e_book_library/core/storage/secure_token_store.dart';
import 'package:e_book_library/features/library/data/library_api.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

Map<String, dynamic> _envelope(
  dynamic data, {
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
  late LibraryApi api;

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
    api = LibraryApi(dio);
  });

  group('UserLibraryItem', () {
    test('parses title/author when both are present', () async {
      dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
        return _envelope(<Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'li-1',
            'bookId': 'b-1',
            'shelfType': 'reading',
            'addedAt': '2026-01-01T00:00:00Z',
            'title': 'The Trial',
            'author': 'Kafka',
          },
        ]);
      });

      final result = await api.getLibrary();

      expect(result.data, isNotNull);
      expect(result.data!.items, hasLength(1));
      expect(result.data!.items.first.title, 'The Trial');
      expect(result.data!.items.first.author, 'Kafka');
    });

    test('rejects payload with only bookTitle/bookAuthor', () async {
      dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
        return _envelope(<Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'li-1',
            'bookId': 'b-1',
            'shelfType': 'reading',
            'addedAt': '2026-01-01T00:00:00Z',
            'bookTitle': 'The Trial',
            'bookAuthor': 'Kafka',
          },
        ]);
      });

      await expectLater(
        api.getLibrary(),
        throwsA(
          isA<ApiFailure>()
              .having((ApiFailure f) => f.code, 'code', 'VALIDATION_ERROR'),
        ),
      );
    });
  });

  group('ContinueReadingItem', () {
    test('parses title/author when both are present', () async {
      dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
        return _envelope(<Map<String, dynamic>>[
          <String, dynamic>{
            'bookId': 'b-1',
            'title': 'The Trial',
            'author': 'Kafka',
            'progressPercent': 0.4,
          },
        ]);
      });

      final result = await api.getContinueReading();

      expect(result.data, hasLength(1));
      expect(result.data!.first.title, 'The Trial');
      expect(result.data!.first.author, 'Kafka');
    });

    test('rejects payload with only bookTitle/bookAuthor', () async {
      dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
        return _envelope(<Map<String, dynamic>>[
          <String, dynamic>{
            'bookId': 'b-1',
            'bookTitle': 'The Trial',
            'bookAuthor': 'Kafka',
            'progressPercent': 0.4,
          },
        ]);
      });

      await expectLater(
        api.getContinueReading(),
        throwsA(
          isA<ApiFailure>()
              .having((ApiFailure f) => f.code, 'code', 'VALIDATION_ERROR'),
        ),
      );
    });
  });

  group('upsertReadingProgress', () {
    test('POSTs durationSeconds when provided', () async {
      final List<RequestOptions> calls = <RequestOptions>[];
      dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
        calls.add(options);
        return _envelope(<String, dynamic>{});
      });

      await api.upsertReadingProgress(
        bookId: 'b-1',
        currentPage: 12,
        durationSeconds: 90,
      );

      expect(calls, hasLength(1));
      expect(calls.first.method, 'POST');
      expect(calls.first.path, ApiConstants.readingProgress);
      expect(calls.first.data, <String, dynamic>{
        'bookId': 'b-1',
        'currentPage': 12,
        'durationSeconds': 90,
      });
    });

    test('omits durationSeconds when null', () async {
      final List<RequestOptions> calls = <RequestOptions>[];
      dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
        calls.add(options);
        return _envelope(<String, dynamic>{});
      });

      await api.upsertReadingProgress(
        bookId: 'b-1',
        currentPage: 12,
      );

      expect(calls.first.data, <String, dynamic>{
        'bookId': 'b-1',
        'currentPage': 12,
      });
    });
  });
}