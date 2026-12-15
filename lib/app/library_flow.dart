import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/network/api_client.dart';
import '../features/auth/auth_controller.dart';
import '../features/auth/auth_form.dart';
import '../features/auth/auth_screen.dart';
import '../features/catalog/catalog_screen.dart';
import '../features/profile/profile_screen.dart';
import 'auth_link.dart';
import 'library_shell.dart';

enum _LibraryPage { catalog, profile }

class LibraryFlow extends StatefulWidget {
  const LibraryFlow({
    super.key,
    required this.client,
    required this.auth,
    required this.link,
  });

  final ApiClient client;
  final AuthController auth;
  final ValueListenable<AuthLink?> link;

  @override
  State<LibraryFlow> createState() => _LibraryFlowState();
}

class _LibraryFlowState extends State<LibraryFlow> {
  AuthController get _auth => widget.auth;
  AuthPage _authPage = AuthPage.onboarding;
  _LibraryPage? _libraryPage;
  AuthLink? _pendingLink;
  String _email = '';
  String? _token;
  bool _busy = false;
  bool _verificationSent = false;
  _LibraryPage? _returnTo;
  ApiFailure? _failure;

  @override
  void initState() {
    super.initState();
    widget.link.addListener(_receiveLink);
    if (widget.link.value != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _receiveLink();
      });
    }
  }

  @override
  void dispose() {
    widget.link.removeListener(_receiveLink);
    super.dispose();
  }

  void _receiveLink() {
    final link = widget.link.value;
    if (link == null) return;
    if (_busy) {
      _pendingLink = link;
    } else {
      _openLink(link);
    }
  }

  void _openLink(AuthLink link) {
    _token = link.token;
    if (link.type == AuthLinkType.reset) {
      _showAuth(_token == null ? AuthPage.expiredReset : AuthPage.reset);
    } else if (_token == null) {
      _showAuth(AuthPage.expiredVerification);
    } else {
      _showAuth(AuthPage.verifying);
      unawaited(_run(_verify));
    }
  }

  void _showAuth(AuthPage page) {
    if (!mounted) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _authPage = page;
      _libraryPage = null;
      if (page != AuthPage.reset && page != AuthPage.verifying) _token = null;
      _failure = null;
    });
  }

  void _showLibrary(_LibraryPage page) {
    if (!mounted) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _libraryPage = page;
      _token = null;
      _failure = null;
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    final sessionEmail = _auth.account?.email;
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await action();
    } on SessionExpired {
      _email = sessionEmail ?? _email;
      _returnTo ??= _libraryPage;
      _showAuth(AuthPage.sessionExpired);
    } on ApiFailure catch (failure) {
      if (mounted) setState(() => _failure = failure);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        final pending = _pendingLink;
        _pendingLink = null;
        if (pending != null) _openLink(pending);
      }
    }
  }

  void _submit(Map<String, String> values) {
    final action = switch (_authPage) {
      AuthPage.signIn => _signIn,
      AuthPage.register => _register,
      AuthPage.resend => _resend,
      AuthPage.forgot => _forgot,
      AuthPage.reset => _reset,
      AuthPage.changePassword => _changePassword,
      AuthPage.enterVerificationLink => (data) => _enterLink(
        data,
        AuthLinkType.verify,
      ),
      AuthPage.enterResetLink => (data) => _enterLink(data, AuthLinkType.reset),
      _ => null,
    };
    if (action != null) unawaited(_run(() => action(values)));
  }

  Future<void> _signIn(Map<String, String> values) async {
    _email = values[AuthField.email.key]!;
    await _auth.signIn(values);
    if (!mounted) return;
    TextInput.finishAutofillContext();
    _verificationSent = false;
    final destination = _returnTo ?? _LibraryPage.profile;
    _returnTo = null;
    _showLibrary(destination);
  }

  Future<void> _register(Map<String, String> values) async {
    _email = values[AuthField.email.key]!;
    await _auth.register(values);
    if (!mounted) return;
    TextInput.finishAutofillContext();
    _verificationSent = false;
    _showAuth(AuthPage.verificationInbox);
    await _sendVerification();
  }

  Future<void> _sendVerification() async {
    try {
      await _auth.api.resendVerification(_email);
    } on ApiFailure catch (failure) {
      if (failure.code != 'INTERNAL_ERROR' && failure.code != 'SERVER_ERROR') {
        rethrow;
      }
      throw ApiFailure(
        failure.code,
        'Couldn’t send the verification email. Try again.',
      );
    }
    _verificationSent = true;
  }

  Future<void> _resend(Map<String, String> values) async {
    _email = values[AuthField.email.key]!;
    await _sendVerification();
    _showAuth(AuthPage.verificationInbox);
  }

  Future<void> _verify() async {
    try {
      await _auth.api.verifyEmail(_token!);
      _showAuth(AuthPage.verified);
    } on ApiFailure catch (failure) {
      if (!_expiredToken(failure)) rethrow;
      _showAuth(AuthPage.expiredVerification);
    }
  }

  bool _expiredToken(ApiFailure failure) =>
      failure.code == 'UNAUTHORIZED' || failure.fields.containsKey('token');

  Future<void> _continueAfterVerification() async {
    if (_auth.account == null) {
      _showAuth(AuthPage.signIn);
      return;
    }
    await _auth.reloadAccount();
    _showLibrary(_LibraryPage.profile);
  }

  Future<void> _forgot(Map<String, String> values) async {
    _email = values[AuthField.email.key]!;
    await _auth.api.forgotPassword(values);
    _showAuth(AuthPage.resetInbox);
  }

  Future<void> _reset(Map<String, String> values) async {
    try {
      await _auth.resetPassword(values, _token!);
    } on ApiFailure catch (failure) {
      if (!_expiredToken(failure)) rethrow;
      _showAuth(AuthPage.expiredReset);
      return;
    }
    _passwordUpdated();
  }

  Future<void> _changePassword(Map<String, String> values) async {
    try {
      await _auth.changePassword(values);
    } on ApiFailure catch (failure) {
      if (failure.code != 'EMAIL_NOT_VERIFIED') rethrow;
      _showAuth(AuthPage.resend);
      return;
    }
    _passwordUpdated();
  }

  void _passwordUpdated() {
    if (!mounted) return;
    TextInput.finishAutofillContext(shouldSave: false);
    _showAuth(AuthPage.resetDone);
  }

  Future<void> _signOut() async {
    await _auth.signOut();
    _email = '';
    _returnTo = null;
    _showAuth(AuthPage.onboarding);
  }

  Future<void> _enterLink(Map<String, String> values, AuthLinkType type) async {
    final uri = Uri.tryParse(values[AuthField.link.key]!);
    final link = uri == null ? null : parseAuthLink(uri, fromPlatform: false);
    if (link == null || link.type != type || link.token == null) {
      throw ApiFailure('INVALID_LINK', '', {
        AuthField.link.key: 'Paste the full link from your email.',
      });
    }
    _pendingLink ??= link;
  }

  void _browse() => _showLibrary(_LibraryPage.catalog);

  void _navigateAuth(AuthPage page) {
    if (_authPage == AuthPage.onboarding) _returnTo = null;
    _showAuth(page);
  }

  void _exitAuthFlow() {
    if (_auth.account == null) {
      _showAuth(AuthPage.signIn);
    } else {
      _showLibrary(_LibraryPage.profile);
    }
  }

  void _leaveCatalog() {
    if (_auth.account == null) {
      _returnTo = _LibraryPage.catalog;
      _showAuth(AuthPage.signIn);
    } else {
      _showLibrary(_LibraryPage.profile);
    }
  }

  VoidCallback? get _back {
    final signedIn = _auth.account != null;
    switch (_libraryPage) {
      case _LibraryPage.catalog:
        return signedIn
            ? () => _showLibrary(_LibraryPage.profile)
            : () => _showAuth(AuthPage.onboarding);
      case _LibraryPage.profile:
        return null;
      case null:
        break;
    }
    return switch (_authPage) {
      AuthPage.onboarding => null,
      AuthPage.signIn || AuthPage.register =>
        _returnTo == _LibraryPage.catalog
            ? _browse
            : () => _showAuth(AuthPage.onboarding),
      AuthPage.forgot => () => _showAuth(AuthPage.signIn),
      AuthPage.verificationInbox || AuthPage.changePassword => _exitAuthFlow,
      AuthPage.resend || AuthPage.enterVerificationLink => () => _showAuth(
        AuthPage.verificationInbox,
      ),
      AuthPage.resetInbox ||
      AuthPage.expiredReset => () => _showAuth(AuthPage.forgot),
      AuthPage.enterResetLink => () => _showAuth(AuthPage.resetInbox),
      _ => _exitAuthFlow,
    };
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _auth,
    builder: (context, _) => LibraryShell(
      back: _busy ? null : _back,
      busy: _busy,
      screenKey: ValueKey(_libraryPage ?? _authPage),
      topPadding: _libraryPage == null ? 16 : 34,
      child: _content(),
    ),
  );

  Widget _content() {
    final account = _auth.account;
    if (_libraryPage == _LibraryPage.catalog) {
      return CatalogScreen(
        client: widget.client,
        signedIn: account != null,
        onExit: _leaveCatalog,
      );
    }
    if (_libraryPage == _LibraryPage.profile && account != null) {
      return ProfileScreen(
        account: account,
        busy: _busy,
        error: _failure?.message,
        onVerify: () {
          _email = account.email;
          _showAuth(AuthPage.verificationInbox);
        },
        onChangePassword: () => _showAuth(AuthPage.changePassword),
        onBrowse: _browse,
        onSignOut: () => _run(_signOut),
      );
    }
    return AuthScreen(
      state: AuthViewState(
        page: _authPage,
        busy: _busy,
        failure: _failure,
        email: _email,
        verificationSent: _verificationSent,
        signedIn: account != null,
      ),
      onNavigate: _navigateAuth,
      onSubmit: _submit,
      onBrowse: _browse,
      onExitAuth: _exitAuthFlow,
      onContinueVerification: () => _run(_continueAfterVerification),
      onRetryVerification: () => _run(_verify),
    );
  }
}
