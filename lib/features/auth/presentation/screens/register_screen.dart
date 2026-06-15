import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final TextEditingController _firstName = TextEditingController();
  final TextEditingController _lastName = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirmPassword = TextEditingController();
  final FocusNode _lastNameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmPasswordFocus = FocusNode();

  String? _firstNameError;
  String? _lastNameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmPasswordError;
  String? _formError;
  bool _submitting = false;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    _lastNameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  void _clearErrors() {
    if (_firstNameError != null ||
        _lastNameError != null ||
        _emailError != null ||
        _passwordError != null ||
        _confirmPasswordError != null ||
        _formError != null) {
      setState(() {
        _firstNameError = null;
        _lastNameError = null;
        _emailError = null;
        _passwordError = null;
        _confirmPasswordError = null;
        _formError = null;
      });
    }
    ref.read(authStateProvider.notifier).clearFormError();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final String firstName = _firstName.text.trim();
    final String lastName = _lastName.text.trim();
    final String email = _email.text.trim();
    final String password = _password.text;
    final String confirmPassword = _confirmPassword.text;

    String? firstNameErr;
    String? lastNameErr;
    String? emailErr;
    String? passwordErr;
    String? confirmPasswordErr;
    if (firstName.isEmpty) firstNameErr = 'First name is required';
    if (lastName.isEmpty) lastNameErr = 'Last name is required';
    if (email.isEmpty || !email.contains('@')) {
      emailErr = 'Enter a valid email';
    }
    if (password.length < 8) {
      passwordErr = 'Password must be at least 8 characters';
    }
    if (confirmPassword != password) {
      confirmPasswordErr = 'Passwords do not match';
    }
    if (firstNameErr != null ||
        lastNameErr != null ||
        emailErr != null ||
        passwordErr != null ||
        confirmPasswordErr != null) {
      setState(() {
        _firstNameError = firstNameErr;
        _lastNameError = lastNameErr;
        _emailError = emailErr;
        _passwordError = passwordErr;
        _confirmPasswordError = confirmPasswordErr;
      });
      return;
    }

    setState(() => _submitting = true);
    await ref
        .read(authStateProvider.notifier)
        .register(
          firstName: firstName,
          lastName: lastName,
          email: email,
          password: password,
        );
    if (!mounted) return;
    final AuthState state =
        ref.read(authStateProvider).value ?? const Unauthenticated();
    if (state is Unauthenticated) {
      setState(() {
        _submitting = false;
        _formError = state.message;
        _firstNameError = state.fieldErrors['firstName'];
        _lastNameError = state.fieldErrors['lastName'];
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
              const SizedBox(height: AppSpacing.lg),
              const _BrandBadge()
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 50.ms)
                  .scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1)),
              const SizedBox(height: AppSpacing.md),
              const Text(
                'Create your account',
                style: AppTypography.displaySm,
                textAlign: TextAlign.center,
              )
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 100.ms)
                  .slideY(begin: 0.15, end: 0, curve: Curves.easeOut),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'It only takes a minute to get started.',
                style: AppTypography.bodyMd.copyWith(
                  color: AppColors.muted,
                ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(duration: 400.ms, delay: 150.ms),
              const SizedBox(height: AppSpacing.lg),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: AppTextField(
                      controller: _firstName,
                      label: 'First name',
                      hint: 'Jane',
                      textInputAction: TextInputAction.next,
                      prefixIcon: Icons.person_outline,
                      errorText: _firstNameError,
                      onChanged: (_) => _clearErrors(),
                      onSubmitted: (_) => _lastNameFocus.requestFocus(),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AppTextField(
                      controller: _lastName,
                      focusNode: _lastNameFocus,
                      label: 'Last name',
                      hint: 'Doe',
                      textInputAction: TextInputAction.next,
                      prefixIcon: Icons.person_outline,
                      errorText: _lastNameError,
                      onChanged: (_) => _clearErrors(),
                      onSubmitted: (_) => _emailFocus.requestFocus(),
                    ),
                  ),
                ],
              ).animate().fadeIn(duration: 400.ms, delay: 200.ms),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _email,
                focusNode: _emailFocus,
                label: 'Email',
                hint: 'you@example.com',
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                prefixIcon: Icons.alternate_email,
                errorText: _emailError,
                onChanged: (_) => _clearErrors(),
                onSubmitted: (_) => _passwordFocus.requestFocus(),
              ).animate().fadeIn(duration: 400.ms, delay: 250.ms),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _password,
                focusNode: _passwordFocus,
                label: 'Password',
                hint: 'At least 8 characters',
                obscureText: true,
                textInputAction: TextInputAction.next,
                onChanged: (_) => _clearErrors(),
                onSubmitted: (_) => _confirmPasswordFocus.requestFocus(),
                prefixIcon: Icons.lock_outline,
                errorText: _passwordError,
              ).animate().fadeIn(duration: 400.ms, delay: 300.ms),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _confirmPassword,
                focusNode: _confirmPasswordFocus,
                label: 'Confirm password',
                hint: 'Re-enter your password',
                obscureText: true,
                textInputAction: TextInputAction.done,
                onChanged: (_) => _clearErrors(),
                onSubmitted: (_) => _submit(),
                prefixIcon: Icons.lock_outline,
                errorText: _confirmPasswordError,
              ).animate().fadeIn(duration: 400.ms, delay: 350.ms),
              if (_formError != null) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                _FormErrorBanner(message: _formError!)
                    .animate()
                    .fadeIn(duration: 300.ms)
                    .shake(hz: 4, curve: Curves.easeInOut),
              ],
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: _submitting ? 'Creating account…' : 'Create account',
                onPressed: _submitting ? null : _submit,
                expand: true,
              ).animate().fadeIn(duration: 400.ms, delay: 400.ms),
              const SizedBox(height: AppSpacing.md),
              Text(
                'By creating an account, you agree to our Terms of Service and Privacy Policy.',
                style: AppTypography.caption.copyWith(color: AppColors.muted),
                textAlign: TextAlign.center,
              ).animate().fadeIn(duration: 400.ms, delay: 450.ms),
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      'Already have an account? ',
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                    GestureDetector(
                      onTap: _submitting
                          ? null
                          : () {
                              _clearErrors();
                              context.go(AppRoutes.login);
                            },
                      child: Text(
                        'Sign in',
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
          Icons.menu_book_rounded,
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
