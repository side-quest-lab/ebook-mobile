import 'package:e_book_library/core/network/api_envelope.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApiEnvelope', () {
    test('parses success envelope with meta and snake_case fields', () {
      final Map<String, dynamic> body = <String, dynamic>{
        'status': <String, dynamic>{
          'code': 'SUCCESS',
          'message': 'ok',
          'request_id': 'req-1',
          'request_time': 1700000000000,
        },
        'data': <String>['a', 'b'],
        'meta': <String, dynamic>{'total': 100, 'limit': 20, 'offset': 0},
      };

      final ApiEnvelope<List<String>> env = ApiEnvelope<List<String>>.fromJson(
        body,
        (dynamic raw) => (raw as List<dynamic>).cast<String>(),
      );

      expect(env.status.code, 'SUCCESS');
      expect(env.status.message, 'ok');
      expect(env.status.requestId, 'req-1');
      expect(env.status.requestTime, 1700000000000);
      expect(env.data, <String>['a', 'b']);
      expect(env.meta, isNotNull);
      expect(env.meta!.total, 100);
      expect(env.meta!.limit, 20);
      expect(env.meta!.offset, 0);
      expect(env.meta!.hasMore, isTrue);
    });

    test('handles missing meta', () {
      final Map<String, dynamic> body = <String, dynamic>{
        'status': <String, dynamic>{
          'code': 'SUCCESS',
          'message': 'ok',
          'request_time': 1,
        },
        'data': <String, dynamic>{'id': '1'},
      };

      final ApiEnvelope<Map<String, dynamic>> env =
          ApiEnvelope<Map<String, dynamic>>.fromJson(
            body,
            (dynamic raw) => (raw as Map).cast<String, dynamic>(),
          );

      expect(env.meta, isNull);
      expect(env.data?['id'], '1');
    });
  });
}
