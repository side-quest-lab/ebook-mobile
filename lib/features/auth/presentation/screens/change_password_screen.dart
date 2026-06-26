import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/auth/presentation/providers/auth_provider.dart';
import 'package:e_book_library/shared/presentation/widgets/app_button.dart';
import 'package:e_book_library/shared/presentation/widgets/app_text_field.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final TextEditingController _oldPassword = TextEditingController();
  final TextEditingController _newPassword = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  final FocusNode _oldFocus = FocusNode();
  final FocusNode _newFocus = FocusNode();
  final FocusNode _confirmFocus = FocusNode();
  String? _oldError;
  String? _newError;
  String? _confirmError;
  String? _formError;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _oldPassword.addListener(_onFieldsChanged);
    _newPassword.addListener(_onFieldsChanged);
    _confirm.addListener(_onFieldsChanged);
  }

  void _onFieldsChanged() {
    if (!mounted) return;
    if (_oldError != null ||
        _newError != null ||
        _confirmError != null ||
        _formError != null) {
      setState(() {
        _oldError = null;
        _newError = null;
        _confirmError = null;
        _formError = null;
      });
    }
  }

  @override
  void dispose() {
    _oldPassword.removeListener(_onFieldsChanged);
    _newPassword.removeListener(_onFieldsChanged);
    _confirm.removeListener(_onFieldsChanged);
    _oldPassword.dispose();
    _newPassword.dispose();
    _confirm.dispose();
    _oldFocus.dispose();
    _newFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final String oldPassword = _oldPassword.text;
    final String newPassword = _newPassword.text;
    final String confirm = _confirm.text;

    String? oldErr;
    String? newErr;
    String? confirmErr;
    if (oldPassword.isEmpty) oldErr = 'Current password is required';
    if (newPassword.length < 8) {
      newErr = 'New password must be at least 8 characters';
    } else if (newPassword == oldPassword) {
      newErr = 'New password must differ from current';
    }
    if (confirm != newPassword) confirmErr = 'Passwords do not match';

    if (oldErr != null || newErr != null || confirmErr != null) {
      setState(() {
        _oldError = oldErr;
        _newError = newErr;
        _confirmError = confirmErr;
      });
      return;
    }

    setState(() {
      _submitting = true;
      _formError = null;
      _oldError = null;
      _newError = null;
      _confirmError = null;
    });
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);
    try {
      await ref.read(authRepositoryProvider).changePassword(
            oldPassword: oldPassword,
            newPassword: newPassword,
          );
      if (!mounted) return;
      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Password updated'),
          behavior: SnackBarBehavior.floating,
        ),
      );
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
        title: const Text('Change password', style: AppTypography.titleMd),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SizedBox(height: AppSpacing.lg),
              const Text(
                'Update your password',
                style: AppTypography.titleLg,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Choose a new password with at least 8 characters.',
                style: AppTypography.bodyMd.copyWith(
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                controller: _oldPassword,
                focusNode: _oldFocus,
                label: 'Current password',
                hint: 'Enter your current password',
                obscureText: true,
                textInputAction: TextInputAction.next,
                prefixIcon: Icons.lock_outline,
                errorText: _oldError,
                onChanged: (_) {
                  if (_oldError != null) {
                    setState(() => _oldError = null);
                  }
                },
                onSubmitted: (_) => _newFocus.requestFocus(),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _newPassword,
                focusNode: _newFocus,
                label: 'New password',
                hint: 'At least 8 characters',
                obscureText: true,
                textInputAction: TextInputAction.next,
                prefixIcon: Icons.lock_outline,
                errorText: _newError,
                onChanged: (_) {
                  if (_newError != null) {
                    setState(() => _newError = null);
                  }
                },
                onSubmitted: (_) => _confirmFocus.requestFocus(),
              ),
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
                label: _submitting ? 'Updating…' : 'Update password',
                onPressed: _submitting ? null : _submit,
                expand: true,
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}