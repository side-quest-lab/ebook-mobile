import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:open_mail/open_mail.dart';

import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/page_heading.dart';
import '../../core/widgets/request_error.dart';
import 'auth_form.dart';
import 'onboarding_view.dart';

enum AuthPage {
  onboarding,
  signIn,
  register,
  verificationInbox,
  resend,
  enterVerificationLink,
  verifying,
  verified,
  expiredVerification,
  forgot,
  resetInbox,
  enterResetLink,
  reset,
  resetDone,
  expiredReset,
  changePassword,
  sessionExpired,
}

class AuthViewState {
  const AuthViewState({
    required this.page,
    required this.busy,
    required this.failure,
    required this.email,
    required this.verificationSent,
    required this.signedIn,
  });

  final AuthPage page;
  final bool busy;
  final ApiFailure? failure;
  final String email;
  final bool verificationSent;
  final bool signedIn;
}

class AuthScreen extends StatelessWidget {
  const AuthScreen({
    super.key,
    required this.state,
    required this.onNavigate,
    required this.onSubmit,
    required this.onBrowse,
    required this.onExitAuth,
    required this.onContinueVerification,
    required this.onRetryVerification,
  });

  final AuthViewState state;
  final ValueChanged<AuthPage> onNavigate;
  final ValueChanged<Map<String, String>> onSubmit;
  final VoidCallback onBrowse;
  final VoidCallback onExitAuth;
  final VoidCallback onContinueVerification;
  final VoidCallback onRetryVerification;

  bool get _invalidCredentials =>
      state.failure?.code == 'UNAUTHORIZED' &&
      state.failure?.fields.containsKey(AuthField.password.key) == true;

  @override
  Widget build(BuildContext context) => switch (state.page) {
    AuthPage.onboarding => OnboardingView(
      busy: state.busy,
      onCreateAccount: () => onNavigate(AuthPage.register),
      onSignIn: () => onNavigate(AuthPage.signIn),
    ),
    AuthPage.signIn => _form(
      'Sign in',
      [AuthField.email, AuthField.password],
      _invalidCredentials ? 'Try signing in again' : 'Sign in',
      beforeSubmit: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: _text('Forgot password?', () => onNavigate(AuthPage.forgot)),
      ),
      footer: _prompt(
        'New to E-Library?',
        'Create an account',
        AuthPage.register,
      ),
    ),
    AuthPage.register => _form(
      'Create an account',
      [
        AuthField.firstName,
        AuthField.lastName,
        AuthField.email,
        AuthField.createPassword,
      ],
      'Create account',
      footer: _prompt('Already have an account?', 'Sign in', AuthPage.signIn),
    ),
    AuthPage.verificationInbox => _messagePage(
      'Verify your email',
      state.verificationSent ? 'Check your inbox' : 'Send a verification link',
      state.verificationSent
          ? 'Open the verification link sent to ${state.email}.'
          : 'We’ll email you a link to verify your address.',
      controls: [
        if (state.verificationSent)
          _primary('Open email app', () => _openMail(context)),
        (state.verificationSent ? _secondary : _primary)(
          state.verificationSent
              ? 'Resend verification email'
              : 'Send verification link',
          () => onNavigate(AuthPage.resend),
        ),
        _text(
          'Paste verification link',
          () => onNavigate(AuthPage.enterVerificationLink),
        ),
        _text(
          !state.signedIn ? 'Back to sign in' : 'Back to profile',
          onExitAuth,
        ),
      ],
    ),
    AuthPage.resend => _form('Resend verification', [
      AuthField.email,
    ], 'Send verification link'),
    AuthPage.enterVerificationLink => _linkForm(verification: true),
    AuthPage.verifying => _messagePage(
      'Verify your email',
      state.busy ? 'Checking your link' : 'Couldn’t verify your email',
      state.busy
          ? 'Please wait while we check your link.'
          : 'Try your link again.',
      controls: [
        if (state.busy && !MediaQuery.disableAnimationsOf(context))
          const Center(child: CircularProgressIndicator())
        else if (!state.busy)
          _primary('Try again', onRetryVerification),
      ],
    ),
    AuthPage.verified => _messagePage(
      'Email verified',
      'Email verified',
      state.signedIn
          ? 'You can now continue to your account.'
          : 'You can now sign in to your account.',
      controls: [
        _primary(
          !state.signedIn ? 'Sign in' : 'Continue',
          onContinueVerification,
        ),
      ],
    ),
    AuthPage.expiredVerification => _expired(verification: true),
    AuthPage.forgot => _form(
      'Forgot password',
      [AuthField.email],
      'Send reset link',
      description: 'Enter the email address for your library account.',
    ),
    AuthPage.resetInbox => _messagePage(
      'Password reset email sent',
      'Check your inbox',
      'If an account exists for that address, you’ll receive a password reset link.',
      controls: [
        _secondary('Back to sign in', () => onNavigate(AuthPage.signIn)),
        _text('Open email app', () => _openMail(context)),
        _text('Paste reset link', () => onNavigate(AuthPage.enterResetLink)),
      ],
    ),
    AuthPage.enterResetLink => _linkForm(verification: false),
    AuthPage.reset => _form('Reset password', [
      AuthField.newPassword,
      AuthField.confirmation,
    ], 'Set new password'),
    AuthPage.resetDone => _messagePage(
      'Password updated',
      'Password updated',
      'Sign in with your new password.',
      controls: [_primary('Sign in', () => onNavigate(AuthPage.signIn))],
    ),
    AuthPage.expiredReset => _expired(verification: false),
    AuthPage.changePassword => _form('Change password', [
      AuthField.oldPassword,
      AuthField.newPassword,
      AuthField.confirmation,
    ], 'Update password'),
    AuthPage.sessionExpired => _messagePage(
      'Session expired',
      'Sign in again',
      'Your session ended. Sign in to continue.',
      background: amberSurface,
      foreground: amber,
      controls: [
        _primary('Sign in', () => onNavigate(AuthPage.signIn)),
        _secondary('Continue browsing', onBrowse),
      ],
    ),
  };

  Widget _form(
    String title,
    List<AuthField> fields,
    String label, {
    String? description,
    Widget? beforeSubmit,
    Widget? footer,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      PageHeading(title),
      if (description != null) ...[
        const SizedBox(height: 12),
        Text(description, style: const TextStyle(color: muted)),
      ],
      const SizedBox(height: 24),
      AuthForm(
        fields: fields,
        submitLabel: label,
        onSubmit: onSubmit,
        busy: state.busy,
        failure: state.failure,
        email: state.email,
        beforeSubmit: beforeSubmit,
        footer: footer,
      ),
    ],
  );

  Widget _linkForm({required bool verification}) => _form(
    verification ? 'Paste verification link' : 'Paste reset link',
    [AuthField.link],
    'Continue',
    description: 'Copy the link from the email and paste it here.',
  );

  Widget _expired({required bool verification}) => _messagePage(
    'Expired account link',
    'This link has expired',
    verification
        ? 'Request a new verification link to continue.'
        : 'Request a new link to reset your password.',
    background: errorSurface,
    foreground: errorInk,
    controls: [
      _secondary(
        'Send a new verification link',
        () => onNavigate(AuthPage.resend),
      ),
      _secondary('Send a new reset link', () => onNavigate(AuthPage.forgot)),
    ],
  );

  Future<void> _openMail(BuildContext context) async {
    try {
      final result = await OpenMail.openMailApp();
      if (result.didOpen) return;
    } on Object catch (error) {
      if (error is! PlatformException && error is! MissingPluginException) {
        rethrow;
      }
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Open your email inbox in another app or browser.'),
        ),
      );
    }
  }

  Widget _messagePage(
    String title,
    String message,
    String description, {
    required List<Widget> controls,
    Color background = sage,
    Color foreground = ink,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      PageHeading(title),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message,
              style: TextStyle(color: foreground, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(description, style: TextStyle(color: foreground)),
          ],
        ),
      ),
      const SizedBox(height: 16),
      if (state.failure case final error?) RequestError(error.message),
      for (final button in controls) ...[button, const SizedBox(height: 8)],
    ],
  );

  Widget _prompt(String message, String action, AuthPage page) => Wrap(
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [Text(message), _text(action, () => onNavigate(page))],
  );

  Widget _primary(String label, VoidCallback action) =>
      FilledButton(onPressed: state.busy ? null : action, child: Text(label));

  Widget _secondary(String label, VoidCallback action) =>
      OutlinedButton(onPressed: state.busy ? null : action, child: Text(label));

  Widget _text(String label, VoidCallback action) =>
      TextButton(onPressed: state.busy ? null : action, child: Text(label));
}
