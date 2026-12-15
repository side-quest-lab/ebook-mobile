import 'package:ebook_mobile/core/network/api_client.dart';

typedef MockReply = Object? Function(
  String path,
  Json? body,
  String? accessToken,
);

class MockApiClient extends ApiClient {
  MockApiClient(this.reply);

  final MockReply reply;

  @override
  Future<Object?> request(
    String path, {
    Json? body,
    String? accessToken,
  }) async => reply(path, body, accessToken);
}

const testAccount = {
  'first_name': 'Sam',
  'last_name': 'Reader',
  'email': 'sam@example.com',
  'email_verified': true,
};

const testSession = {
  'user': testAccount,
  'tokens': {'access_token': 'access-1', 'refresh_token': 'refresh-1'},
};

bool isDiscoveryPath(String path) =>
    path == '/api/categories' ||
    path == '/api/banners' ||
    path.startsWith('/api/books') ||
    path.startsWith('/api/users/continue-reading');
