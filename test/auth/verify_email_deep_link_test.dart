import 'package:e_book_library/core/router/deep_link_handler.dart';
import 'package:e_book_library/core/router/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DeepLinkHandler', () {
    test('emits verify-email location for token-bearing verify-email URI',
        () async {
      final DeepLinkHandler handler = DeepLinkHandler();
      final Future<List<String>> first = handler.locations.take(1).toList();

      handler.handle(Uri.parse('ebooklibrary://verify-email?token=abc123'));

      final List<String> values = await first.timeout(
        const Duration(seconds: 1),
      );
      expect(values, hasLength(1));
      expect(values.first, AppRoutes.verifyEmailWithToken('abc123'));
      await handler.dispose();
    });

    test('ignores verify-email URI without token', () async {
      final DeepLinkHandler handler = DeepLinkHandler();
      final Future<List<String>> events = handler.locations.take(1).toList();

      handler.handle(Uri.parse('ebooklibrary://verify-email'));

      final List<String> values = await events.timeout(
        const Duration(milliseconds: 100),
        onTimeout: () => <String>[],
      );
      expect(values, isEmpty);
      await handler.dispose();
    });

    test('reset-password and verify-email are independent', () async {
      final DeepLinkHandler handler = DeepLinkHandler();
      final Future<List<String>> events = handler.locations.take(2).toList();

      handler.handle(Uri.parse('ebooklibrary://reset-password?token=r1'));
      handler.handle(Uri.parse('ebooklibrary://verify-email?token=v1'));

      final List<String> values = await events.timeout(
        const Duration(seconds: 1),
      );
      expect(values, <String>[
        AppRoutes.resetPasswordWithToken('r1'),
        AppRoutes.verifyEmailWithToken('v1'),
      ]);
      await handler.dispose();
    });
  });
}