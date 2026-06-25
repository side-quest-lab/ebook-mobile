import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:e_book_library/core/router/app_routes.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_radii.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/auth/presentation/providers/auth_provider.dart';
import 'package:e_book_library/shared/presentation/widgets/app_button.dart';
import 'package:e_book_library/shared/presentation/widgets/app_text_field.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key, this.token});

  final String? token;

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  late final TextEditingController _token = TextEditingController(
    text: widget.token ?? '',
  );
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  final FocusNode _tokenFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmFocus = FocusNode();
  String? _tokenError;
  String? _passwordError;
  String? _confirmError;
  String? _formError;
  bool _submitting = false;

  @override
  void dispose() {
    _token.dispose();
    _password.dispose();
    _confirm.dispose();
    _tokenFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final String token = _token.text.trim();
    final String password = _password.text;
    final String confirm = _confirm.text;

    String? tokenErr;
    String? passwordErr;
    String? confirmErr;
    if (token.isEmpty) tokenErr = 'Reset token is required';
    if (password.length < 8) {
      passwordErr = 'Password must be at least 8 characters';
    }
    if (confirm != password) confirmErr = 'Passwords do not match';

    if (tokenErr != null || passwordErr != null || confirmErr != null) {
      setState(() {
        _tokenError = tokenErr;
        _passwordError = passwordErr;
        _confirmError = confirmErr;
      });
      return;
    }

    setState(() {
      _submitting = true;
      _formError = null;
      _tokenError = null;
      _passwordError = null;
      _confirmError = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .resetPassword(token: token, newPassword: password);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password reset. Please sign in.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.go(AppRoutes.login);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _formError = error.toString();
        _submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.ink),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SizedBox(height: AppSpacing.lg),
              const _BrandBadge()
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 50.ms)
                  .scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1)),
              const SizedBox(height: AppSpacing.lg),
              const Text(
                'Reset your password',
                style: AppTypography.displaySm,
                textAlign: TextAlign.center,
              )
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 100.ms)
                  .slideY(begin: 0.15, end: 0, curve: Curves.easeOut),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Enter the reset token from your email and choose a new password.',
                style: AppTypography.bodyMd.copyWith(
                  color: AppColors.muted,
                ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(duration: 400.ms, delay: 150.ms),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                controller: _token,
                focusNode: _tokenFocus,
                label: 'Reset token',
                hint: 'Paste the token from your email',
                textInputAction: TextInputAction.next,
                prefixIcon: Icons.vpn_key_outlined,
                errorText: _tokenError,
                onChanged: (_) {
                  if (_tokenError != null) {
                    setState(() => _tokenError = null);
                  }
                },
                onSubmitted: (_) => _passwordFocus.requestFocus(),
              ).animate().fadeIn(duration: 400.ms, delay: 200.ms),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _password,
                focusNode: _passwordFocus,
                label: 'New password',
                hint: 'At least 8 characters',
                obscureText: true,
                textInputAction: TextInputAction.next,
                prefixIcon: Icons.lock_outline,
                errorText: _passwordError,
                onChanged: (_) {
                  if (_passwordError != null) {
                    setState(() => _passwordError = null);
                  }
                },
                onSubmitted: (_) => _confirmFocus.requestFocus(),
              ).animate().fadeIn(duration: 400.ms, delay: 250.ms),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _confirm,
                focusNode: _confirmFocus,
                label: 'Confirm new password',
                hint: 'Re-enter your new password',
                obscureText: true,
                textInputAction: TextInputAction.done,
                prefixIcon: Icons.lock_outline,
                errorText: _confirmError,
                onChanged: (_) {
                  if (_confirmError != null) {
                    setState(() => _confirmError = null);
                  }
                },
                onSubmitted: (_) => _submit(),
              ).animate().fadeIn(duration: 400.ms, delay: 300.ms),
              if (_formError != null) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                _FormErrorBanner(message: _formError!)
                    .animate()
                    .fadeIn(duration: 300.ms)
                    .shake(hz: 4, curve: Curves.easeInOut),
              ],
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: _submitting ? 'Resetting…' : 'Reset password',
                onPressed: _submitting ? null : _submit,
                expand: true,
              ).animate().fadeIn(duration: 400.ms, delay: 350.ms),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}

class _BrandBadge extends StatelessWidget {
  const _BrandBadge();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(AppRadii.xl),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.25),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Icon(
          Icons.lock_reset_rounded,
          color: AppColors.onPrimary,
          size: 32,
        ),
      ),
    );
  }
}

class _FormErrorBanner extends StatelessWidget {
  const _FormErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.error,
            size: 18,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: AppTypography.bodySm.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}