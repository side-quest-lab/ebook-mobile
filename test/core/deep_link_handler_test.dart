import 'package:e_book_library/core/router/deep_link_handler.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DeepLinkHandler', () {
    test('emits reset-password location for token-bearing reset-password URI',
        () async {
      final DeepLinkHandler handler = DeepLinkHandler();
      final Future<List<String>> first = handler.locations.take(1).toList();

      handler.handle(Uri.parse('ebooklibrary://reset-password?token=abc123'));

      final List<String> values = await first.timeout(
        const Duration(seconds: 1),
      );
      expect(values, hasLength(1));
      expect(values.first, '/reset-password?token=abc123');
      await handler.dispose();
    });

    test('ignores reset-password URI without token', () async {
      final DeepLinkHandler handler = DeepLinkHandler();
      final Future<List<String>> events = handler.locations.take(1).toList();

      handler.handle(Uri.parse('ebooklibrary://reset-password'));

      final List<String> values = await events.timeout(
        const Duration(milliseconds: 100),
        onTimeout: () => <String>[],
      );
      expect(values, isEmpty);
      await handler.dispose();
    });

    test('ignores unknown hosts', () async {
      final DeepLinkHandler handler = DeepLinkHandler();
      final Future<List<String>> events = handler.locations.take(1).toList();

      handler.handle(Uri.parse('ebooklibrary://something-else?x=1'));

      final List<String> values = await events.timeout(
        const Duration(milliseconds: 100),
        onTimeout: () => <String>[],
      );
      expect(values, isEmpty);
      await handler.dispose();
    });

    test('ignores foreign schemes', () async {
      final DeepLinkHandler handler = DeepLinkHandler();
      final Future<List<String>> events = handler.locations.take(1).toList();

      handler.handle(Uri.parse('https://example.com/reset-password?token=x'));

      final List<String> values = await events.timeout(
        const Duration(milliseconds: 100),
        onTimeout: () => <String>[],
      );
      expect(values, isEmpty);
      await handler.dispose();
    });

    test('locations stream is broadcast', () {
      final DeepLinkHandler handler = DeepLinkHandler();
      expect(handler.locations.isBroadcast, isTrue);
      handler.dispose();
    });
  });
}