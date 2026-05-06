import 'package:e_book_library/core/router/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/core/animations/animation_constants.dart';
import 'package:e_book_library/features/auth/domain/auth_exceptions.dart';
import 'package:e_book_library/features/auth/presentation/providers/auth_providers.dart';
import 'package:e_book_library/shared/presentation/widgets/widgets.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();

  bool _isLoading = false;
  bool _rememberMe = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await ref.read(authProvider.notifier).login(
            _emailController.text.trim(),
            _passwordController.text,
          );
      if (mounted) context.go(AppRoutes.home);
    } on AuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusBarHeight = MediaQuery.of(context).padding.top;

    return TransparentStatusBarScaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      body: Container(
        width: size.width,
        height: size.height,
        decoration: BoxDecoration(
          color: isDark ? AppColors.black : AppColors.white,
        ),
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: EdgeInsets.only(
                left: AppSpacing.lg,
                right: AppSpacing.lg,
                top: statusBarHeight,
                bottom: MediaQuery.of(context).padding.bottom,
              ),
              child: Column(
                children: [
                  const SizedBox(height: AppSpacing.xl),

                  Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [AppColors.primary, AppColors.primaryLight],
                          ),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: const Icon(
                          PhosphorIconsFill.books,
                          size: 40,
                          color: Colors.white,
                        ),
                      )
                      .animate()
                      .fadeIn(duration: AppAnimations.durationNormal)
                      .scale(
                        begin: const Offset(0.8, 0.8),
                        curve: Curves.easeOut,
                      ),

                  const SizedBox(height: AppSpacing.xl),

                  Column(
                        children: [
                          Text(
                            'Welcome Back',
                            style: AppTypography.headlineMedium.copyWith(
                              color: isDark ? Colors.white : AppColors.black,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Continue your reading adventure',
                            style: AppTypography.bodyLarge.copyWith(
                              color: isDark
                                  ? const Color(0xFFEEEEEE)
                                  : const Color(0xFF424242),
                            ),
                          ),
                        ],
                      )
                      .animate(delay: const Duration(milliseconds: 100))
                      .fadeIn()
                      .slideY(begin: 0.2, end: 0, curve: Curves.easeOut),

                  const SizedBox(height: AppSpacing.xxl),

                  Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppTextField(
                              controller: _emailController,
                              focusNode: _emailFocusNode,
                              label: 'Email Address',
                              hint: 'your@email.com',
                              prefixIcon: PhosphorIconsDuotone.envelope,
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Enter your email';
                                }
                                if (!value.contains('@')) {
                                  return 'Enter a valid email';
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: AppSpacing.lg),

                            AppTextField(
                              controller: _passwordController,
                              focusNode: _passwordFocusNode,
                              label: 'Password',
                              hint: '••••••••',
                              prefixIcon: PhosphorIconsDuotone.lock,
                              obscureText: true,
                              textInputAction: TextInputAction.done,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Enter your password';
                                }
                                if (value.length < 6) {
                                  return 'At least 6 characters required';
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: AppSpacing.md),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                GestureDetector(
                                  onTap: () => setState(
                                    () => _rememberMe = !_rememberMe,
                                  ),
                                  child: Row(
                                    children: [
                                      AnimatedContainer(
                                        duration: AppAnimations.durationFast,
                                        width: 20,
                                        height: 20,
                                        decoration: BoxDecoration(
                                          color: _rememberMe
                                              ? AppColors.primary
                                              : Colors.transparent,
                                          borderRadius: BorderRadius.circular(
                                            5,
                                          ),
                                          border: Border.all(
                                            color: _rememberMe
                                                ? AppColors.primary
                                                : (isDark
                                                      ? const Color(0xFF757575)
                                                      : const Color(
                                                          0xFFBDBDBD,
                                                        )),
                                            width: 1.5,
                                          ),
                                        ),
                                        child: _rememberMe
                                            ? const Icon(
                                                Icons.check,
                                                size: 14,
                                                color: Colors.white,
                                              )
                                            : null,
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Text(
                                        'Remember me',
                                        style: AppTypography.bodyMedium
                                            .copyWith(
                                              color: isDark
                                                  ? const Color(0xFFBDBDBD)
                                                  : const Color(0xFF757575),
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {},
                                  child: Text(
                                    'Forgot Password?',
                                    style: AppTypography.labelMedium.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: AppSpacing.xl),

                            AppButton(
                              text: 'Sign in',
                              isLoading: _isLoading,
                              onPressed: _isLoading ? null : _handleLogin,
                            ),
                          ],
                        ),
                      )
                      .animate(delay: const Duration(milliseconds: 150))
                      .fadeIn()
                      .slideY(begin: 0.1, end: 0, curve: Curves.easeOut),

                  const SizedBox(height: AppSpacing.xl),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Don't have an account? ",
                        style: AppTypography.bodyMedium.copyWith(
                          color: isDark
                              ? const Color(0xFFBDBDBD)
                              : const Color(0xFF757575),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => context.push('/register'),
                        child: Text(
                          'Sign Up',
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ).animate(delay: const Duration(milliseconds: 250)).fadeIn(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
