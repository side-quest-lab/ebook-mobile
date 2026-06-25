import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_radii.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/auth/presentation/providers/auth_provider.dart';
import 'package:e_book_library/shared/presentation/widgets/app_button.dart';
import 'package:e_book_library/shared/presentation/widgets/app_text_field.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final TextEditingController _email = TextEditingController();
  final FocusNode _emailFocus = FocusNode();
  String? _emailError;
  String? _formError;
  bool _submitting = false;
  bool _submitted = false;

  @override
  void dispose() {
    _email.dispose();
    _emailFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final String email = _email.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _emailError = 'Enter a valid email');
      return;
    }
    setState(() {
      _submitting = true;
      _emailError = null;
      _formError = null;
    });
    try {
      await ref.read(authRepositoryProvider).forgotPassword(email);
      if (!mounted) return;
      setState(() {
        _submitted = true;
        _submitting = false;
      });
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
                'Forgot your password?',
                style: AppTypography.displaySm,
                textAlign: TextAlign.center,
              )
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 100.ms)
                  .slideY(begin: 0.15, end: 0, curve: Curves.easeOut),
              const SizedBox(height: AppSpacing.xs),
              Text(
                _submitted
                    ? "We've sent a reset link if the address is on file."
                    : "Enter your email and we'll send you a reset link.",
                style: AppTypography.bodyMd.copyWith(
                  color: AppColors.muted,
                ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(duration: 400.ms, delay: 150.ms),
              const SizedBox(height: AppSpacing.xl),
              AppTextField(
                controller: _email,
                focusNode: _emailFocus,
                label: 'Email',
                hint: 'you@example.com',
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                prefixIcon: Icons.alternate_email,
                errorText: _emailError,
                onSubmitted: (_) => _submit(),
                onChanged: (_) {
                  if (_emailError != null || _formError != null) {
                    setState(() {
                      _emailError = null;
                      _formError = null;
                    });
                  }
                },
              ).animate().fadeIn(duration: 400.ms, delay: 200.ms),
              if (_formError != null) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                _FormErrorBanner(message: _formError!)
                    .animate()
                    .fadeIn(duration: 300.ms)
                    .shake(hz: 4, curve: Curves.easeInOut),
              ],
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: _submitting
                    ? 'Sending…'
                    : (_submitted ? 'Resend link' : 'Send reset link'),
                onPressed: _submitting ? null : _submit,
                expand: true,
              ).animate().fadeIn(duration: 400.ms, delay: 250.ms),
              const SizedBox(height: AppSpacing.md),
              Center(
                child: GestureDetector(
                  onTap: _submitting ? null : () => context.pop(),
                  child: Text(
                    'Back to sign in',
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ).animate().fadeIn(duration: 400.ms, delay: 300.ms),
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