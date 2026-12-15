import '../../core/network/api_client.dart';

class AuthApi {
  const AuthApi(this._client);

  final ApiClient _client;

  Future<Session> signIn(Json values) async =>
      _readSession(await _request('login', body: values));
  Future<Session> register(Json values) async =>
      _readSession(await _request('register', body: values));
  Future<Account> account(String access) async =>
      _readAccount(await _request('me', access: access));
  Future<Tokens> refresh(String refresh) async =>
      _readTokens(await _request('refresh', body: {'refresh_token': refresh}));
  Future<void> signOut(String refresh) async =>
      _request('logout', body: {'refresh_token': refresh});
  Future<void> resendVerification(String email) async =>
      _request('resend-verification', body: {'email': email});
  Future<void> verifyEmail(String token) async =>
      _request('verify-email', body: {'token': token});
  Future<void> forgotPassword(Json values) async =>
      _request('forgot-password?platform=mobile', body: values);
  Future<void> resetPassword(Json values, String token) async =>
      _request('reset-password', body: {...values, 'token': token});
  Future<void> changePassword(String access, Json values) async =>
      _request('change-password', body: values, access: access);

  Future<Object?> _request(String action, {Json? body, String? access}) =>
      _client.request('/api/auth/$action', body: body, accessToken: access);
}

typedef Account = ({String name, String email, bool verified});
typedef Tokens = ({String access, String refresh});
typedef Session = ({Account account, Tokens tokens});

Account _readAccount(Object? data) {
  if (data case {
    'first_name': final String first,
    'last_name': final String last,
    'email': final String email,
    'email_verified': final bool verified,
  }) {
    return (name: '$first $last'.trim(), email: email, verified: verified);
  }
  throw const ApiFailure(
    'RESPONSE_ERROR',
    'Couldn’t read your account details.',
  );
}

Tokens _readTokens(Object? data) {
  if (data
      case {
        'access_token': final String access,
        'refresh_token': final String refresh,
      }
      when access.isNotEmpty && refresh.isNotEmpty) {
    return (access: access, refresh: refresh);
  }
  throw const ApiFailure('RESPONSE_ERROR', 'Couldn’t start your session.');
}

Session _readSession(Object? data) {
  if (data case {'user': final account, 'tokens': final tokens}) {
    return (account: _readAccount(account), tokens: _readTokens(tokens));
  }
  throw const ApiFailure('RESPONSE_ERROR', 'Couldn’t start your session.');
}
