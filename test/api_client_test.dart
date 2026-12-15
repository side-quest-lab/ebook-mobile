import 'dart:convert';
import 'dart:io';

import 'package:ebook_mobile/core/network/api_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads the domain outcome even when the API returns HTTP 200', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final api = ApiClient(baseUri: Uri.http('127.0.0.1:${server.port}'));

    final request = api.request(
      '/api/auth/change-password',
      accessToken: 'test-access',
      body: {
        'old_password': 'current password',
        'new_password': 'new password',
      },
    );
    final result = expectLater(
      request,
      throwsA(
        isA<ApiFailure>().having(
          (failure) => failure.code,
          'code',
          'UNAUTHORIZED',
        ),
      ),
    );

    final incoming = await server.first;
    expect(incoming.uri.path, '/api/auth/change-password');
    expect(incoming.method, 'POST');
    expect(
      incoming.headers.value(HttpHeaders.authorizationHeader),
      'Bearer test-access',
    );
    expect(jsonDecode(await utf8.decoder.bind(incoming).join()), {
      'old_password': 'current password',
      'new_password': 'new password',
    });
    incoming.response
      ..headers.contentType = ContentType.json
      ..write('{"status":{"code":"UNAUTHORIZED","message":"Unauthorized"}}');
    await incoming.response.close();
    await result;
  });
}
