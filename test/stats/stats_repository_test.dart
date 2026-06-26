import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:e_book_library/config/app_config.dart';
import 'package:e_book_library/config/env.dart';
import 'package:e_book_library/core/constants/api_constants.dart';
import 'package:e_book_library/core/network/api_error.dart';
import 'package:e_book_library/core/network/dio_client.dart';
import 'package:e_book_library/core/storage/secure_token_store.dart';
import 'package:e_book_library/features/stats/data/stats_api.dart';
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

Map<String, dynamic> _goalPayload({String id = 'g-1'}) {
  return <String, dynamic>{
    'id': id,
    'type': 'PAGES',
    'targetValue': 100,
    'currentValue': 12,
    'periodStart': '2026-06-01',
    'periodEnd': '2026-06-30',
    'isActive': true,
  };
}

void main() {
  setUpAll(() {
    registerFallbackValue(<String, String>{});
  });

  late _MockSecureStorage storage;
  late DioClient dio;
  late StatsApi api;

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
    api = StatsApi(dio);
  });

  group('patchGoal', () {
    test('PATCHes /api/users/goals/{id} with only provided fields', () async {
      final List<RequestOptions> calls = <RequestOptions>[];
      dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
        calls.add(options);
        return _envelope(_goalPayload(id: 'g-1'));
      });

      final result = await api.patchGoal('g-1', targetValue: 200);

      expect(calls, hasLength(1));
      expect(calls.first.method, 'PATCH');
      expect(calls.first.path, ApiConstants.goalById('g-1'));
      expect(calls.first.data, <String, dynamic>{'targetValue': 200});
      expect(result.data!.targetValue, 100);
    });

    test('omits null fields from the PATCH body', () async {
      final List<RequestOptions> calls = <RequestOptions>[];
      dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
        calls.add(options);
        return _envelope(_goalPayload());
      });

      await api.patchGoal('g-1');

      expect(calls.first.data, <String, dynamic>{});
    });

    test('surfaces ApiFailure on NOT_FOUND', () async {
      dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
        return _envelope(
          <String, dynamic>{},
          code: 'NOT_FOUND',
          message: 'Goal not found',
        );
      });

      await expectLater(
        api.patchGoal('missing'),
        throwsA(
          isA<ApiFailure>().having(
            (ApiFailure f) => f.code,
            'code',
            'NOT_FOUND',
          ),
        ),
      );
    });
  });

  group('deleteGoal', () {
    test('DELETEs /api/users/goals/{id}', () async {
      final List<RequestOptions> calls = <RequestOptions>[];
      dio.raw.httpClientAdapter = _Adapter((RequestOptions options) async {
        calls.add(options);
        return _envelope(<String, dynamic>{});
      });

      await api.deleteGoal('g-1');

      expect(calls, hasLength(1));
      expect(calls.first.method, 'DELETE');
      expect(calls.first.path, ApiConstants.goalById('g-1'));
    });
  });
}