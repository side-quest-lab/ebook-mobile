import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:e_book_library/core/router/app_routes.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/auth/presentation/providers/auth_provider.dart';
import 'package:e_book_library/shared/presentation/widgets/app_button.dart';

class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key, this.token});

  final String? token;

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  bool _verifying = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final String? token = widget.token;
      if (token != null && token.isNotEmpty) {
        _verify(token);
      } else {
        setState(() => _error = 'Missing verification token');
      }
    });
  }

  Future<void> _verify(String token) async {
    if (_verifying) return;
    setState(() {
      _verifying = true;
      _error = null;
    });
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(authRepositoryProvider).verifyEmail(token);
      if (!mounted) return;
      context.go(AppRoutes.home);
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Email verified'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _verifying = false;
        _error = error.toString();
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
          onPressed: () => context.go(AppRoutes.home),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Icon(
                  _error == null
                      ? Icons.mark_email_read_outlined
                      : Icons.error_outline_rounded,
                  size: 64,
                  color: _error == null
                      ? AppColors.primary
                      : AppColors.error,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  _error == null
                      ? 'Verifying your email…'
                      : 'Verification failed',
                  style: AppTypography.titleLg,
                  textAlign: TextAlign.center,
                ),
                if (_error != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _error!,
                    style: AppTypography.bodyMd.copyWith(
                      color: AppColors.muted,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(
                    label: 'Back to home',
                    onPressed: () => context.go(AppRoutes.home),
                    expand: true,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}