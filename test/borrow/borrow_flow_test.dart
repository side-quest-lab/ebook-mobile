import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:e_book_library/config/app_config.dart';
import 'package:e_book_library/config/env.dart';
import 'package:e_book_library/core/constants/api_constants.dart';
import 'package:e_book_library/core/network/api_error.dart';
import 'package:e_book_library/core/network/dio_client.dart';
import 'package:e_book_library/core/storage/secure_token_store.dart';
import 'package:e_book_library/features/borrow/data/borrow_api.dart';
import 'package:e_book_library/features/borrow/domain/borrow_repository.dart';
import 'package:e_book_library/features/borrow/domain/entities/borrow.dart';
import 'package:e_book_library/features/borrow/presentation/providers/borrow_providers.dart';
import 'package:e_book_library/features/books/domain/books_repository.dart';
import 'package:e_book_library/features/books/domain/entities/book.dart';
import 'package:e_book_library/features/books/presentation/providers/books_providers.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mocktail/mocktail.dart';

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

class _MockBorrowRepository extends Mock implements BorrowRepository {}

class _MockBooksRepository extends Mock implements BooksRepository {}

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

Map<String, dynamic> _validationErrorEnvelope(Map<String, String> fields) {
  return <String, dynamic>{
    'status': <String, dynamic>{
      'code': 'VALIDATION_ERROR',
      'message': 'Validation failed',
      'request_id': 'req-1',
      'request_time': 0,
    },
    'data': fields,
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

Map<String, dynamic> _borrowPayload({String id = 'bw-1'}) {
  return <String, dynamic>{
    'id': id,
    'bookId': 'b-1',
    'bookTitle': 'Sample',
    'bookAuthor': 'Author',
    'formatType': 'digital',
    'status': 'active',
    'borrowedAt': '2026-06-01T00:00:00Z',
    'dueDate': '2026-06-15T00:00:00Z',
    'renewalCount': 0,
    'maxRenewals': 2,
  };
}

void main() {
  setUpAll(() async {
    registerFallbackValue(<String, String>{});
    Hive.init(Directory.systemTemp.createTempSync().path);
    for (final String name in <String>[
      'box_books',
      'box_book_detail',
      'box_categories',
      'box_banners',
      'box_user_profile',
      'box_library',
      'box_continue_reading',
      'box_borrows_active',
      'box_borrows_history',
      'box_notifications',
      'box_stats',
      'box_achievements',
      'box_goals',
      'box_chapters',
      'box_presigned',
      'box_settings',
    ]) {
      if (!Hive.isBoxOpen(name)) {
        await Hive.openBox<Map<dynamic, dynamic>>(name);
      }
    }
  });

  late _MockSecureStorage storage;
  late DioClient dio;
  late BorrowApi borrowApi;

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
    borrowApi = BorrowApi(dio);
  });

  group('createBorrow wire format', () {
    test('omits copyId when null', () async {
      final List<RequestOptions> calls = <RequestOptions>[];
      dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
        calls.add(options);
        return _envelope(_borrowPayload());
      });

      await borrowApi.createBorrow(bookId: 'b-1', formatType: 'digital');

      expect(calls, hasLength(1));
      expect(calls.first.path, ApiConstants.borrows);
      expect(
        calls.first.data,
        <String, dynamic>{'bookId': 'b-1', 'formatType': 'digital'},
      );
    });

    test('omits copyId when empty', () async {
      final List<RequestOptions> calls = <RequestOptions>[];
      dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
        calls.add(options);
        return _envelope(_borrowPayload());
      });

      await borrowApi.createBorrow(
        bookId: 'b-1',
        formatType: 'physical',
        copyId: '',
      );

      expect(calls.first.data, isNot(contains('copyId')));
    });

    test('passes copyId through when provided', () async {
      final List<RequestOptions> calls = <RequestOptions>[];
      dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
        calls.add(options);
        return _envelope(_borrowPayload());
      });

      await borrowApi.createBorrow(
        bookId: 'b-1',
        formatType: 'physical',
        copyId: 'copy-7',
      );

      expect(calls.first.data, <String, dynamic>{
        'bookId': 'b-1',
        'formatType': 'physical',
        'copyId': 'copy-7',
      });
    });

    test('VALIDATION_ERROR with formatType fieldError is surfaced as ApiFailure',
        () async {
      dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
        return _validationErrorEnvelope(<String, String>{
          'formatType': 'no digital copies available',
        });
      });

      await expectLater(
        borrowApi.createBorrow(bookId: 'b-1', formatType: 'digital'),
        throwsA(
          isA<ApiFailure>()
              .having((ApiFailure f) => f.code, 'code', 'VALIDATION_ERROR')
              .having(
                (ApiFailure f) => f.fieldErrors['formatType'],
                'formatType fieldError',
                'no digital copies available',
              ),
        ),
      );
    });
  });

  group('post-borrow detail invalidation', () {
    test('createBorrowProvider invalidates bookDetailProvider(bookId)',
        () async {
      final _MockBorrowRepository borrowRepo = _MockBorrowRepository();
      final _MockBooksRepository booksRepo = _MockBooksRepository();

      const Book firstBook = Book(
        id: 'b-1',
        title: 'Sample',
        author: 'Author',
        availableCopies: 3,
        totalCopies: 5,
        formats: <String>['digital'],
      );
      const Book refreshedBook = Book(
        id: 'b-1',
        title: 'Sample',
        author: 'Author',
        availableCopies: 2,
        totalCopies: 5,
        formats: <String>['digital'],
      );

      int detailCalls = 0;
      when(() => booksRepo.detail(any())).thenAnswer((_) async {
        detailCalls++;
        return detailCalls == 1 ? firstBook : refreshedBook;
      });
      when(() => borrowRepo.createBorrow(
            bookId: any(named: 'bookId'),
            formatType: any(named: 'formatType'),
            copyId: any(named: 'copyId'),
          )).thenAnswer((_) async => const Borrow(
            id: 'bw-1',
            bookId: 'b-1',
            bookTitle: 'Sample',
            bookAuthor: 'Author',
            formatType: 'digital',
            status: 'active',
            borrowedAt: '2026-06-01T00:00:00Z',
            dueDate: '2026-06-15T00:00:00Z',
          ));

      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          borrowRepositoryProvider.overrideWithValue(borrowRepo),
          booksRepositoryProvider.overrideWithValue(booksRepo),
        ],
      );
      addTearDown(container.dispose);

      final Book initial = await container.read(bookDetailProvider('b-1').future);
      expect(initial.availableCopies, 3);
      expect(detailCalls, 1);

      await container.read(createBorrowProvider)(
        bookId: 'b-1',
        formatType: 'digital',
      );

      final Book afterBorrow = await container.read(bookDetailProvider('b-1').future);
      expect(afterBorrow.availableCopies, 2);
      expect(detailCalls, 2,
          reason: 'createBorrowProvider must invalidate bookDetailProvider');
    });

    test('createBorrowProvider forwards optional copyId to the repository',
        () async {
      final _MockBorrowRepository borrowRepo = _MockBorrowRepository();
      final _MockBooksRepository booksRepo = _MockBooksRepository();
      when(() => booksRepo.detail(any())).thenAnswer((_) async => const Book(
            id: 'b-1',
            title: 'Sample',
            author: 'Author',
            availableCopies: 1,
            totalCopies: 1,
            formats: <String>['physical'],
          ));
      when(() => borrowRepo.createBorrow(
            bookId: any(named: 'bookId'),
            formatType: any(named: 'formatType'),
            copyId: any(named: 'copyId'),
          )).thenAnswer((_) async => const Borrow(
            id: 'bw-2',
            bookId: 'b-1',
            bookTitle: 'Sample',
            bookAuthor: 'Author',
            formatType: 'physical',
            status: 'active',
            borrowedAt: '2026-06-01T00:00:00Z',
            dueDate: '2026-06-15T00:00:00Z',
          ));

      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          borrowRepositoryProvider.overrideWithValue(borrowRepo),
          booksRepositoryProvider.overrideWithValue(booksRepo),
        ],
      );
      addTearDown(container.dispose);

      await container.read(createBorrowProvider)(
        bookId: 'b-1',
        formatType: 'physical',
        copyId: 'copy-7',
      );

      final VerificationResult v = verify(
        () => borrowRepo.createBorrow(
          bookId: captureAny(named: 'bookId'),
          formatType: captureAny(named: 'formatType'),
          copyId: captureAny(named: 'copyId'),
        ),
      );
      v.called(1);
      expect(v.captured[0], 'b-1');
      expect(v.captured[1], 'physical');
      expect(v.captured[2], 'copy-7');
    });
  });
}