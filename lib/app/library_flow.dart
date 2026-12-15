import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/network/api_client.dart';
import '../core/widgets/page_frame.dart';
import '../features/auth/auth_api.dart';
import '../features/auth/auth_controller.dart';
import '../features/auth/auth_form.dart';
import '../features/auth/auth_screen.dart';
import '../features/catalog/book_details_screen.dart';
import '../features/catalog/catalog_api.dart';
import '../features/catalog/catalog_models.dart';
import '../features/catalog/catalog_screen.dart';
import '../features/home/home_screen.dart';
import '../features/profile/profile_screen.dart';
import 'auth_link.dart';
import 'library_placeholders.dart';
import 'library_shell.dart';

enum _LibraryTab { home, browse, library, profile }

class LibraryFlow extends StatefulWidget {
  const LibraryFlow({
    super.key,
    required this.client,
    required this.auth,
    required this.link,
    this.bypassAuth = true,
  });

  final ApiClient client;
  final AuthController auth;
  final ValueListenable<AuthLink?> link;
  final bool bypassAuth;

  @override
  State<LibraryFlow> createState() => _LibraryFlowState();
}

class _LibraryFlowState extends State<LibraryFlow> {
  AuthController get _auth => widget.auth;
  late final CatalogApi _catalogApi = CatalogApi(widget.client);
  final _homeController = HomeController();
  final _browseController = BrowseController();
  AuthPage _authPage = AuthPage.onboarding;
  _LibraryTab? _tab;
  AuthLink? _pendingLink;
  String _email = '';
  String? _token;
  bool _busy = false;
  bool _verificationSent = false;
  _LibraryTab? _returnTo;
  ApiFailure? _failure;

  @override
  void initState() {
    super.initState();
    if (widget.bypassAuth) _tab = _LibraryTab.home;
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
    _browseController.dispose();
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
      _tab = null;
      if (page != AuthPage.reset && page != AuthPage.verifying) _token = null;
      _failure = null;
    });
  }

  void _showTab(_LibraryTab tab) {
    if (!mounted) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _tab = tab;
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
      _returnTo ??= _tab;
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
    final destination = _returnTo ?? _LibraryTab.home;
    _returnTo = null;
    _showTab(destination);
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
    _showTab(_LibraryTab.profile);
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
    _browseController.selectCategory(null);
    if (widget.bypassAuth) {
      _showTab(_LibraryTab.home);
    } else {
      _showAuth(AuthPage.onboarding);
    }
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

  void _browse() => _showTab(_LibraryTab.browse);

  void _openSearch() {
    _showTab(_LibraryTab.browse);
    _browseController.focusSearch();
  }

  void _openFilters() {
    _showTab(_LibraryTab.browse);
    _browseController.openFilters();
  }

  void _selectCategory(String? category) {
    _showTab(_LibraryTab.browse);
    _browseController.selectCategory(category);
  }

  void _openBook(String bookId, {BookItem? initial}) {
    BookDetailsScreen.open(
      context,
      api: _catalogApi,
      bookId: bookId,
      initialBook: initial,
    );
  }

  void _navigateAuth(AuthPage page) {
    if (_authPage == AuthPage.onboarding) _returnTo = null;
    _showAuth(page);
  }

  void _exitAuthFlow() {
    if (_auth.account != null) {
      _showTab(_LibraryTab.profile);
    } else if (_returnTo case final tab?) {
      _returnTo = null;
      _showTab(tab);
    } else {
      _showAuth(AuthPage.signIn);
    }
  }

  void _leaveCatalog() {
    if (_auth.account == null) {
      _returnTo = _LibraryTab.browse;
      _showAuth(AuthPage.signIn);
    } else {
      _showTab(_LibraryTab.profile);
    }
  }

  VoidCallback? get _back {
    final signedIn = _auth.account != null;
    if (_tab != null) {
      return !widget.bypassAuth && !signedIn && _tab == _LibraryTab.browse
          ? () => _showAuth(AuthPage.onboarding)
          : null;
    }
    return switch (_authPage) {
      AuthPage.onboarding => null,
      AuthPage.signIn || AuthPage.register =>
        _returnTo != null
            ? () {
                final tab = _returnTo!;
                _returnTo = null;
                _showTab(tab);
              }
            : (widget.bypassAuth
                  ? () => _showTab(_LibraryTab.home)
                  : () => _showAuth(AuthPage.onboarding)),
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
    builder: (context, _) {
      final account = _auth.account;
      final tabbed = _tab != null && (account != null || widget.bypassAuth);
      return LibraryShell(
        back: _busy ? null : _back,
        busy: _busy,
        scrollable: !tabbed,
        tabIndex: tabbed ? _tab!.index : null,
        onTabSelected: (index) => _showTab(_LibraryTab.values[index]),
        screenKey: ValueKey(tabbed ? 'library-tabs' : (_tab ?? _authPage)),
        topPadding: _tab == null ? 16 : 24,
        child: _content(account),
      );
    },
  );

  Widget _content(Account? account) {
    if (_tab != null && (account != null || widget.bypassAuth)) {
      return IndexedStack(
        index: _tab!.index,
        children: [
          PageScrollFrame(
            topPadding: 20,
            onRefresh: _homeController.refresh,
            child: HomeScreen(
              api: _catalogApi,
              auth: _auth,
              controller: _homeController,
              onOpenSearch: _openSearch,
              onOpenFilters: _openFilters,
              onSelectCategory: _selectCategory,
              onOpenBook: _openBook,
            ),
          ),
          PageScrollFrame(
            topPadding: 20,
            onRefresh: _browseController.refresh,
            child: CatalogScreen(
              client: widget.client,
              signedIn: account != null,
              controller: _browseController,
              onOpenBook: (book) => _openBook(book.id, initial: book),
            ),
          ),
          PageScrollFrame(
            topPadding: 20,
            child: MyLibraryPlaceholder(onBrowse: _browse),
          ),
          PageScrollFrame(
            topPadding: 20,
            child: account != null
                ? ProfileScreen(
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
                  )
                : SignedOutProfile(
                    onSignIn: () {
                      _returnTo = _LibraryTab.profile;
                      _showAuth(AuthPage.signIn);
                    },
                    onCreateAccount: () {
                      _returnTo = _LibraryTab.profile;
                      _showAuth(AuthPage.register);
                    },
                  ),
          ),
        ],
      );
    }
    if (_tab == _LibraryTab.browse) {
      return CatalogScreen(
        client: widget.client,
        signedIn: false,
        controller: _browseController,
        onExit: _leaveCatalog,
        onOpenBook: (book) => _openBook(book.id, initial: book),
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
