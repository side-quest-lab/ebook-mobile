import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:e_book_library/config/app_config.dart';
import 'package:e_book_library/config/env.dart';
import 'package:e_book_library/core/constants/api_constants.dart';
import 'package:e_book_library/core/network/dio_client.dart';
import 'package:e_book_library/core/storage/secure_token_store.dart';
import 'package:e_book_library/features/books/data/books_api.dart';
import 'package:e_book_library/features/library/data/library_api.dart';
import 'package:e_book_library/features/profile/data/profile_api.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

Map<String, dynamic> _envelope(
  Object? data, {
  Map<String, dynamic>? meta,
  String code = 'SUCCESS',
  String message = 'ok',
}) {
  final Map<String, dynamic> body = <String, dynamic>{
    'status': <String, dynamic>{
      'code': code,
      'message': message,
      'request_id': 'req-1',
      'request_time': 0,
    },
    'data': data,
  };
  if (meta != null) body['meta'] = meta;
  return body;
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
  late BooksApi booksApi;
  late LibraryApi libraryApi;
  late ProfileApi profileApi;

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
    booksApi = BooksApi(dio);
    libraryApi = LibraryApi(dio);
    profileApi = ProfileApi(dio);
  });

  group('P10 #22 getSearchSuggestions', () {
    test('GETs /api/books/search/suggestions with q and parses list', () async {
      final List<RequestOptions> calls = <RequestOptions>[];
      dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
        calls.add(options);
        return _envelope(<dynamic>[
          <String, dynamic>{
            'id': 'b-1',
            'title': 'Sample',
            'author': 'Author',
          },
          <String, dynamic>{
            'id': 'b-2',
            'title': 'Another',
            'author': 'Author 2',
            'coverUrl': 'https://cdn/cover.jpg',
          },
        ]);
      });

      final result = await booksApi.getSearchSuggestions('sampl');

      expect(calls, hasLength(1));
      expect(calls.first.method, 'GET');
      expect(calls.first.path, ApiConstants.searchSuggestions);
      expect(calls.first.queryParameters, <String, dynamic>{'q': 'sampl'});
      expect(result.data, hasLength(2));
      expect(result.data!.first.id, 'b-1');
      expect(result.data!.first.title, 'Sample');
      expect(result.data!.last.coverUrl, 'https://cdn/cover.jpg');
    });

    test('returns empty list when payload is not a list', () async {
      dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
        return _envelope(<String, dynamic>{'unexpected': 'shape'});
      });

      final result = await booksApi.getSearchSuggestions('x');

      expect(result.data, isEmpty);
    });
  });

  group('P10 #24 setShelves', () {
    test('PUTs the shelves list to /api/users/library/{bookId}', () async {
      final List<RequestOptions> calls = <RequestOptions>[];
      dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
        calls.add(options);
        return _envelope(<String, dynamic>{});
      });

      await libraryApi.setShelves(
        bookId: 'b-1',
        shelves: <String>{'reading', 'favorites'},
      );

      expect(calls, hasLength(1));
      expect(calls.first.method, 'PUT');
      expect(calls.first.path, ApiConstants.userLibraryItem('b-1'));
      expect(calls.first.data, <String, dynamic>{
        'shelves': <String>['reading', 'favorites'],
      });
    });
  });

  group('P10 #25 status on upsertReadingProgress', () {
    test('forwards status when provided', () async {
      final List<RequestOptions> calls = <RequestOptions>[];
      dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
        calls.add(options);
        return _envelope(<String, dynamic>{});
      });

      await libraryApi.upsertReadingProgress(
        bookId: 'b-1',
        currentPage: 10,
        status: 'finished',
      );

      expect(calls.first.data, <String, dynamic>{
        'bookId': 'b-1',
        'currentPage': 10,
        'status': 'finished',
      });
    });

    test('omits status when null', () async {
      final List<RequestOptions> calls = <RequestOptions>[];
      dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
        calls.add(options);
        return _envelope(<String, dynamic>{});
      });

      await libraryApi.upsertReadingProgress(bookId: 'b-1', currentPage: 5);

      expect(calls.first.data, <String, dynamic>{
        'bookId': 'b-1',
        'currentPage': 5,
      });
    });
  });

  group('P10 #26 notification preferences', () {
    test('GET /api/users/notification-preferences and parses map', () async {
      final List<RequestOptions> calls = <RequestOptions>[];
      dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
        calls.add(options);
        return _envelope(<String, dynamic>{
          'preferences': <String, dynamic>{
            'borrow': true,
            'due_date': false,
          },
        });
      });

      final result = await profileApi.getNotificationPreferences();

      expect(calls.first.method, 'GET');
      expect(calls.first.path, ApiConstants.notificationPreferences);
      expect(result.data!.preferences, <String, bool>{
        'borrow': true,
        'due_date': false,
      });
    });

    test('PATCH forwards the preferences map', () async {
      final List<RequestOptions> calls = <RequestOptions>[];
      dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
        calls.add(options);
        return _envelope(<String, dynamic>{
          'preferences': <String, dynamic>{'borrow': false},
        });
      });

      final result = await profileApi.patchNotificationPreferences(
        <String, bool>{'borrow': false},
      );

      expect(calls.first.method, 'PATCH');
      expect(calls.first.path, ApiConstants.notificationPreferences);
      expect(calls.first.data, <String, dynamic>{
        'preferences': <String, bool>{'borrow': false},
      });
      expect(result.data!.preferences, <String, bool>{'borrow': false});
    });
  });
}