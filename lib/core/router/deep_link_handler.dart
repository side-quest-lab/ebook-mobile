import 'dart:async';

import 'package:e_book_library/core/router/app_routes.dart';

class DeepLinkHandler {
  DeepLinkHandler();

  static const String scheme = 'ebooklibrary';

  final StreamController<String> _controller =
      StreamController<String>.broadcast();

  Stream<String> get locations => _controller.stream;

  void handle(Uri uri) {
    if (uri.scheme != scheme) return;
    switch (uri.host) {
      case 'reset-password':
        final String token = uri.queryParameters['token'] ?? '';
        if (token.isEmpty) return;
        _controller.add(AppRoutes.resetPasswordWithToken(token));
      case 'verify-email':
        final String token = uri.queryParameters['token'] ?? '';
        if (token.isEmpty) return;
        _controller.add(AppRoutes.verifyEmailWithToken(token));
      default:
        break;
    }
  }

  Future<void> dispose() => _controller.close();
}