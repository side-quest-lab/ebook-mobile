import 'package:flutter/foundation.dart';

import '../../core/network/api_client.dart';
import 'auth_api.dart';

const _incorrectPasswordMessage = 'Incorrect password';

class AuthController extends ChangeNotifier {
  AuthController(this.api);

  final AuthApi api;
  _ActiveSession? _session;
  bool _disposed = false;

  Account? get account => _session?.account;

  Future<void> signIn(Json values) async {
    try {
      _setSession(_ActiveSession(await api.signIn(values)));
    } on ApiFailure catch (failure) {
      if (failure.code == 'UNAUTHORIZED') {
        throw const ApiFailure('UNAUTHORIZED', '', {
          'password': 'Check your email and password.',
        });
      }
      rethrow;
    }
  }

  Future<void> register(Json values) async =>
      _setSession(_ActiveSession(await api.register(values)));

  Future<void> reloadAccount() async {
    final session = _requiredSession();
    final account = await _authorized(session, api.account);
    _checkCurrent(session);
    session.account = account;
    notifyListeners();
  }

  Future<void> changePassword(Json values) async {
    final session = _requiredSession();
    try {
      await _authorized(
        session,
        (access) => api.changePassword(access, values),
      );
    } on ApiFailure catch (failure) {
      if (failure.message == _incorrectPasswordMessage) {
        throw const ApiFailure('INCORRECT_PASSWORD', '', {
          'old_password': 'Current password is incorrect.',
        });
      }
      rethrow;
    }
    if (identical(_session, session)) _setSession(null);
  }

  Future<void> signOut() async {
    final session = _session;
    if (session == null) return;
    await session.refreshing;
    _checkCurrent(session);
    await api.signOut(session.tokens.refresh);
    if (identical(_session, session)) _setSession(null);
  }

  Future<void> resetPassword(Json values, String token) async {
    await api.resetPassword(values, token);
    _setSession(null);
  }

  Future<T> authorized<T>(Future<T> Function(String accessToken) request) =>
      _authorized(_requiredSession(), request);

  _ActiveSession _requiredSession() {
    final session = _session;
    if (session == null) throw const SessionExpired();
    return session;
  }

  Future<T> _authorized<T>(
    _ActiveSession session,
    Future<T> Function(String access) request,
  ) async {
    final access = session.tokens.access;
    try {
      return await request(access);
    } on ApiFailure catch (failure) {
      if (!_shouldRefresh(failure)) rethrow;
    }

    _checkCurrent(session);
    try {
      if (session.tokens.access == access) {
        await (session.refreshing ??= _refresh(session));
      }
      _checkCurrent(session);
      return await request(session.tokens.access);
    } on ApiFailure catch (failure) {
      if (!_shouldRefresh(failure)) rethrow;
      if (identical(_session, session)) _setSession(null);
      throw const SessionExpired();
    }
  }

  bool _shouldRefresh(ApiFailure failure) =>
      failure.code == 'UNAUTHORIZED' &&
      failure.message != _incorrectPasswordMessage;

  Future<void> _refresh(_ActiveSession session) async {
    try {
      final tokens = await api.refresh(session.tokens.refresh);
      _checkCurrent(session);
      session.tokens = tokens;
    } finally {
      session.refreshing = null;
    }
  }

  void _checkCurrent(_ActiveSession session) {
    if (!identical(_session, session)) throw const SessionExpired();
  }

  void _setSession(_ActiveSession? session) {
    if (_disposed) return;
    _session = session;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _session = null;
    super.dispose();
  }
}

class SessionExpired implements Exception {
  const SessionExpired();
}

class _ActiveSession {
  _ActiveSession(Session session)
    : account = session.account,
      tokens = session.tokens;

  Account account;
  Tokens tokens;
  Future<void>? refreshing;
}
