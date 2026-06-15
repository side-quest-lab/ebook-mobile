import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import 'package:e_book_library/core/router/app_routes.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_radii.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/auth/domain/entities/auth_state.dart';
import 'package:e_book_library/shared/presentation/widgets/app_button.dart';
import 'package:e_book_library/shared/presentation/widgets/app_text_field.dart';
import 'package:e_book_library/features/auth/presentation/providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final FocusNode _passwordFocus = FocusNode();
  String? _emailError;
  String? _passwordError;
  String? _formError;
  bool _submitting = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _clearErrors() {
    if (_emailError != null || _passwordError != null || _formError != null) {
      setState(() {
        _emailError = null;
        _passwordError = null;
        _formError = null;
      });
    }
    ref.read(authStateProvider.notifier).clearFormError();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final String email = _email.text.trim();
    final String password = _password.text;
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _emailError = 'Enter a valid email');
      return;
    }
    if (password.isEmpty) {
      setState(() => _passwordError = 'Enter your password');
      return;
    }
    setState(() => _submitting = true);
    await ref
        .read(authStateProvider.notifier)
        .login(email: email, password: password);
    if (!mounted) return;
    final AuthState state =
        ref.read(authStateProvider).value ?? const Unauthenticated();
    if (state is Unauthenticated) {
      setState(() {
        _submitting = false;
        _formError = state.message;
        _emailError = state.fieldErrors['email'];
        _passwordError = state.fieldErrors['password'];
      });
      return;
    }
    setState(() => _submitting = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SizedBox(height: AppSpacing.xl),
              const SizedBox(height: AppSpacing.xl),
              const _BrandBadge()
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 50.ms)
                  .scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1)),
              const SizedBox(height: AppSpacing.lg),
              const Text(
                'Welcome back',
                style: AppTypography.displaySm,
                textAlign: TextAlign.center,
              )
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 100.ms)
                  .slideY(begin: 0.15, end: 0, curve: Curves.easeOut),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Sign in to continue your reading.',
                style: AppTypography.bodyMd.copyWith(
                  color: AppColors.muted,
                ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(duration: 400.ms, delay: 150.ms),
              const SizedBox(height: AppSpacing.xl),
              AppTextField(
                controller: _email,
                label: 'Email',
                hint: 'you@example.com',
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                prefixIcon: Icons.alternate_email,
                errorText: _emailError,
                onChanged: (_) => _clearErrors(),
                onSubmitted: (_) => _passwordFocus.requestFocus(),
              ).animate().fadeIn(duration: 400.ms, delay: 200.ms),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _password,
                label: 'Password',
                hint: '••••••••',
                focusNode: _passwordFocus,
                obscureText: true,
                textInputAction: TextInputAction.done,
                onChanged: (_) => _clearErrors(),
                onSubmitted: (_) => _submit(),
                prefixIcon: Icons.lock_outline,
                errorText: _passwordError,
              ).animate().fadeIn(duration: 400.ms, delay: 250.ms),
              if (_formError != null) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                _FormErrorBanner(message: _formError!)
                    .animate()
                    .fadeIn(duration: 300.ms)
                    .shake(hz: 4, curve: Curves.easeInOut),
              ],
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _submitting
                      ? null
                      : () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Forgot password flow coming soon'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        },
                  child: Text(
                    'Forgot password?',
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ).animate().fadeIn(duration: 400.ms, delay: 300.ms),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: _submitting ? 'Signing in…' : 'Sign in',
                onPressed: _submitting ? null : _submit,
                expand: true,
              ).animate().fadeIn(duration: 400.ms, delay: 350.ms),
              const SizedBox(height: AppSpacing.lg),
              const _DividerWithText(text: 'or continue with').animate().fadeIn(
                    duration: 400.ms,
                    delay: 400.ms,
                  ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _SocialButton(
                      iconAsset: 'assets/icons/google.svg',
                      label: 'Google',
                      onTap: _submitting ? null : () {},
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _SocialButton(
                      iconAsset: 'assets/icons/apple.svg',
                      label: 'Apple',
                      onTap: _submitting ? null : () {},
                    ),
                  ),
                ],
              ).animate().fadeIn(duration: 400.ms, delay: 450.ms),
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      "Don't have an account? ",
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                    GestureDetector(
                      onTap: _submitting
                          ? null
                          : () {
                              _clearErrors();
                              context.push(AppRoutes.register);
                            },
                      child: Text(
                        'Sign up',
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 400.ms, delay: 500.ms),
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
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(AppRadii.xl),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.25),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: const Icon(
          Icons.menu_book_rounded,
          color: AppColors.onPrimary,
          size: 36,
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

class _DividerWithText extends StatelessWidget {
  const _DividerWithText({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const Expanded(child: Divider(color: AppColors.hairline, height: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(
            text,
            style: AppTypography.caption.copyWith(color: AppColors.muted),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.hairline, height: 1)),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.iconAsset,
    required this.label,
    required this.onTap,
  });

  final String iconAsset;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        side: const BorderSide(color: AppColors.hairline),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              SvgPicture.asset(
                iconAsset,
                width: 20,
                height: 20,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(label, style: AppTypography.bodySm),
            ],
          ),
        ),
      ),
    );
  }
}
