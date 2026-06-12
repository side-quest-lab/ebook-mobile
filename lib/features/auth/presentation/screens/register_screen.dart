import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/presentation/widgets/app_button.dart';
import '../../../../shared/presentation/widgets/app_text_field.dart';
import '../../domain/entities/auth_state.dart';
import '../providers/auth_provider.dart';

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
  final FocusNode _lastNameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();

  String? _firstNameError;
  String? _lastNameError;
  String? _emailError;
  String? _passwordError;
  String? _formError;
  bool _submitting = false;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _password.dispose();
    _lastNameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final String firstName = _firstName.text.trim();
    final String lastName = _lastName.text.trim();
    final String email = _email.text.trim();
    final String password = _password.text;

    String? firstNameErr;
    String? lastNameErr;
    String? emailErr;
    String? passwordErr;
    if (firstName.isEmpty) firstNameErr = 'First name is required';
    if (lastName.isEmpty) lastNameErr = 'Last name is required';
    if (email.isEmpty || !email.contains('@')) {
      emailErr = 'Enter a valid email';
    }
    if (password.length < 8) {
      passwordErr = 'Password must be at least 8 characters';
    }
    if (firstNameErr != null ||
        lastNameErr != null ||
        emailErr != null ||
        passwordErr != null) {
      setState(() {
        _firstNameError = firstNameErr;
        _lastNameError = lastNameErr;
        _emailError = emailErr;
        _passwordError = passwordErr;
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
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SizedBox(height: AppSpacing.md),
              const Text('Create your account', style: AppTypography.displaySm),
              const SizedBox(height: AppSpacing.xs),
              const Text(
                'It only takes a minute to get started.',
                style: AppTypography.bodyMd,
              ),
              const SizedBox(height: AppSpacing.xl),
              AppTextField(
                controller: _firstName,
                label: 'First name',
                hint: 'Jane',
                textInputAction: TextInputAction.next,
                prefixIcon: Icons.person_outline,
                errorText: _firstNameError,
                onSubmitted: (_) => _lastNameFocus.requestFocus(),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _lastName,
                focusNode: _lastNameFocus,
                label: 'Last name',
                hint: 'Doe',
                textInputAction: TextInputAction.next,
                prefixIcon: Icons.person_outline,
                errorText: _lastNameError,
                onSubmitted: (_) => _emailFocus.requestFocus(),
              ),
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
                onSubmitted: (_) => _passwordFocus.requestFocus(),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _password,
                focusNode: _passwordFocus,
                label: 'Password',
                hint: 'At least 8 characters',
                obscureText: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                prefixIcon: Icons.lock_outline,
                errorText: _passwordError,
              ),
              if (_formError != null) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                Text(
                  _formError!,
                  style: AppTypography.bodySm.copyWith(color: AppColors.error),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: _submitting ? 'Creating account…' : 'Create account',
                onPressed: _submitting ? null : _submit,
                expand: true,
              ),
              const SizedBox(height: AppSpacing.md),
              Center(
                child: TextButton(
                  onPressed: _submitting
                      ? null
                      : () => context.go(AppRoutes.login),
                  child: const Text('I already have an account'),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}
