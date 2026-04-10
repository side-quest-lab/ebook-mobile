import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/animations/animation_constants.dart';
import '../../../../shared/presentation/widgets/widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _acceptTerms = false;
  bool _isLoading = false;
  int _currentStep = 0;

  late final AnimationController _stepIndicatorController;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _stepIndicatorController = AnimationController(
      vsync: this,
      duration: AppAnimations.durationMedium,
    )..forward();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _stepIndicatorController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < 2) {
      setState(() => _currentStep++);
      _pageController.nextPage(
        duration: AppAnimations.durationNormal,
        curve: AppAnimations.decelerate,
      );
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.previousPage(
        duration: AppAnimations.durationNormal,
        curve: AppAnimations.decelerate,
      );
    }
  }

  void _handleRegister() async {
    if (!_formKey.currentState!.validate() || !_acceptTerms) return;

    setState(() => _isLoading = true);

    // Simulate registration
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() => _isLoading = false);
      context.go('/interests');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return TransparentStatusBarScaffold(
      body: Stack(
        children: [
          // Background gradient
          Container(
            height: MediaQuery.of(context).size.height * 0.35,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primary,
                  AppColors.primaryLight,
                  AppColors.secondary,
                ],
              ),
            ),
          ),

          // Decorative circles
          Positioned(
                top: -50,
                right: -50,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
              )
              .animate(onPlay: (c) => c.repeat())
              .scale(
                duration: 3.seconds,
                begin: const Offset(0.9, 0.9),
                end: const Offset(1.1, 1.1),
              )
              .then()
              .scale(
                duration: 3.seconds,
                begin: const Offset(1.1, 1.1),
                end: const Offset(0.9, 0.9),
              ),

          // Main content
          SafeArea(
            child: Column(
              children: [
                // App bar
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      AppIconButton(
                        icon: PhosphorIcons.arrowLeft(
                          PhosphorIconsStyle.regular,
                        ),
                        onPressed: () {
                          if (_currentStep > 0) {
                            _previousStep();
                          } else {
                            context.pop();
                          }
                        },
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                        color: Colors.white,
                      ),
                      const Spacer(),
                      Text(
                        'Create Account',
                        style: AppTypography.titleMedium.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(width: 48),
                    ],
                  ),
                ).animate().fadeIn().slideY(begin: -0.2, end: 0),

                // Step indicator
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                    vertical: AppSpacing.md,
                  ),
                  child: _StepIndicator(
                    currentStep: _currentStep,
                    totalSteps: 3,
                  ),
                ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2, end: 0),

                // Form card
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(top: AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: theme.scaffoldBackgroundColor,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(32),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 20,
                          offset: const Offset(0, -5),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: PageView(
                        controller: _pageController,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          _buildPersonalInfoStep(theme),
                          _buildAccountStep(theme),
                          _buildConfirmStep(theme),
                        ],
                      ),
                    ),
                  ),
                ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoStep(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Personal Information',
            style: AppTypography.headlineSmall.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ).animate().fadeIn().slideX(begin: -0.1, end: 0),

          const SizedBox(height: AppSpacing.xs),

          Text(
            'Let\'s start with your basic information',
            style: AppTypography.bodyMedium.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ).animate().fadeIn(delay: 50.ms).slideX(begin: -0.1, end: 0),

          const SizedBox(height: AppSpacing.xl),

          // Full name
          AppTextField(
            controller: _fullNameController,
            label: 'Full Name',
            hint: 'Enter your full name',
            prefixIcon: PhosphorIcons.user(PhosphorIconsStyle.regular),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your name';
              }
              return null;
            },
          ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1, end: 0),

          const SizedBox(height: AppSpacing.lg),

          // Date of birth (optional UI placeholder)
          AppTextField(
            label: 'Date of Birth (Optional)',
            hint: 'Select your birth date',
            prefixIcon: PhosphorIcons.calendar(PhosphorIconsStyle.regular),
            readOnly: true,
            onTap: () {
              // Show date picker
            },
          ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.1, end: 0),

          const SizedBox(height: AppSpacing.xl * 2),

          // Next button
          AppButton(
            text: 'Continue',
            onPressed: () {
              if (_fullNameController.text.isNotEmpty) {
                _nextStep();
              }
            },
            isFullWidth: true,
            icon: PhosphorIcons.arrowRight(PhosphorIconsStyle.bold),
          ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),
        ],
      ),
    );
  }

  Widget _buildAccountStep(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Account Details',
            style: AppTypography.headlineSmall.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ).animate().fadeIn().slideX(begin: -0.1, end: 0),

          const SizedBox(height: AppSpacing.xs),

          Text(
            'Set up your login credentials',
            style: AppTypography.bodyMedium.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ).animate().fadeIn(delay: 50.ms).slideX(begin: -0.1, end: 0),

          const SizedBox(height: AppSpacing.xl),

          // Email
          AppTextField(
            controller: _emailController,
            label: 'Email Address',
            hint: 'Enter your email',
            prefixIcon: PhosphorIcons.envelope(PhosphorIconsStyle.regular),
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your email';
              }
              if (!value.contains('@')) {
                return 'Please enter a valid email';
              }
              return null;
            },
          ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1, end: 0),

          const SizedBox(height: AppSpacing.lg),

          // Password
          AppTextField(
            controller: _passwordController,
            label: 'Password',
            hint: 'Create a password',
            prefixIcon: PhosphorIcons.lock(PhosphorIconsStyle.regular),
            obscureText: _obscurePassword,
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword
                    ? PhosphorIcons.eye(PhosphorIconsStyle.regular)
                    : PhosphorIcons.eyeSlash(PhosphorIconsStyle.regular),
              ),
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a password';
              }
              if (value.length < 8) {
                return 'Password must be at least 8 characters';
              }
              return null;
            },
          ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.1, end: 0),

          const SizedBox(height: AppSpacing.lg),

          // Confirm Password
          AppTextField(
            controller: _confirmPasswordController,
            label: 'Confirm Password',
            hint: 'Confirm your password',
            prefixIcon: PhosphorIcons.lockKey(PhosphorIconsStyle.regular),
            obscureText: _obscureConfirmPassword,
            suffixIcon: IconButton(
              icon: Icon(
                _obscureConfirmPassword
                    ? PhosphorIcons.eye(PhosphorIconsStyle.regular)
                    : PhosphorIcons.eyeSlash(PhosphorIconsStyle.regular),
              ),
              onPressed: () => setState(
                () => _obscureConfirmPassword = !_obscureConfirmPassword,
              ),
            ),
            validator: (value) {
              if (value != _passwordController.text) {
                return 'Passwords do not match';
              }
              return null;
            },
          ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0),

          const SizedBox(height: AppSpacing.md),

          // Password strength indicator
          _PasswordStrengthIndicator(
            password: _passwordController.text,
          ).animate().fadeIn(delay: 250.ms),

          const SizedBox(height: AppSpacing.xl * 2),

          // Next button
          AppButton(
            text: 'Continue',
            onPressed: () {
              if (_emailController.text.isNotEmpty &&
                  _passwordController.text.isNotEmpty &&
                  _passwordController.text == _confirmPasswordController.text) {
                _nextStep();
              }
            },
            isFullWidth: true,
            icon: PhosphorIcons.arrowRight(PhosphorIconsStyle.bold),
          ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2, end: 0),
        ],
      ),
    );
  }

  Widget _buildConfirmStep(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Review & Confirm',
            style: AppTypography.headlineSmall.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ).animate().fadeIn().slideX(begin: -0.1, end: 0),

          const SizedBox(height: AppSpacing.xs),

          Text(
            'Please review your information before creating your account',
            style: AppTypography.bodyMedium.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ).animate().fadeIn(delay: 50.ms).slideX(begin: -0.1, end: 0),

          const SizedBox(height: AppSpacing.xl),

          // Summary card
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest.withValues(
                alpha: 0.5,
              ),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Column(
              children: [
                _buildSummaryRow(
                  theme,
                  icon: PhosphorIcons.user(PhosphorIconsStyle.fill),
                  label: 'Name',
                  value: _fullNameController.text.isEmpty
                      ? 'Not provided'
                      : _fullNameController.text,
                ),
                const Divider(height: AppSpacing.xl),
                _buildSummaryRow(
                  theme,
                  icon: PhosphorIcons.envelope(PhosphorIconsStyle.fill),
                  label: 'Email',
                  value: _emailController.text.isEmpty
                      ? 'Not provided'
                      : _emailController.text,
                ),
                const Divider(height: AppSpacing.xl),
                _buildSummaryRow(
                  theme,
                  icon: PhosphorIcons.lock(PhosphorIconsStyle.fill),
                  label: 'Password',
                  value: '••••••••',
                ),
              ],
            ),
          ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1, end: 0),

          const SizedBox(height: AppSpacing.xl),

          // Terms checkbox
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: _acceptTerms,
                onChanged: (value) =>
                    setState(() => _acceptTerms = value ?? false),
                activeColor: AppColors.primary,
              ),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: AppTypography.bodySmall.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    children: [
                      const TextSpan(text: 'I agree to the '),
                      TextSpan(
                        text: 'Terms of Service',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                        recognizer: TapGestureRecognizer()..onTap = () {},
                      ),
                      const TextSpan(text: ' and '),
                      TextSpan(
                        text: 'Privacy Policy',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                        recognizer: TapGestureRecognizer()..onTap = () {},
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ).animate().fadeIn(delay: 150.ms),

          const SizedBox(height: AppSpacing.xl * 2),

          // Register button
          AppButton(
            text: 'Create Account',
            onPressed: _acceptTerms ? _handleRegister : null,
            isLoading: _isLoading,
            isFullWidth: true,
          ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),

          const SizedBox(height: AppSpacing.lg),

          // Social signup
          Center(
            child: Column(
              children: [
                Text(
                  'Or sign up with',
                  style: AppTypography.bodySmall.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _SocialButton(
                      icon: 'assets/icons/google.svg',
                      onPressed: () {},
                    ),
                    const SizedBox(width: AppSpacing.md),
                    _SocialButton(
                      icon: 'assets/icons/apple.svg',
                      onPressed: () {},
                    ),
                    const SizedBox(width: AppSpacing.md),
                    _SocialButton(
                      icon: 'assets/icons/facebook.svg',
                      onPressed: () {},
                    ),
                  ],
                ),
              ],
            ),
          ).animate().fadeIn(delay: 250.ms),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    ThemeData theme, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTypography.caption.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                value,
                style: AppTypography.bodyMedium.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        Icon(
          PhosphorIcons.pencilSimple(PhosphorIconsStyle.regular),
          color: theme.colorScheme.onSurfaceVariant,
          size: 18,
        ),
      ],
    );
  }
}

// Step indicator widget
class _StepIndicator extends StatelessWidget {
  final int currentStep;
  final int totalSteps;

  const _StepIndicator({required this.currentStep, required this.totalSteps});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(totalSteps, (index) {
        final isActive = index == currentStep;
        final isCompleted = index < currentStep;

        return Expanded(
          child: Row(
            children: [
              // Step circle
              AnimatedContainer(
                duration: AppAnimations.durationNormal,
                width: isActive ? 32 : 24,
                height: isActive ? 32 : 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted || isActive
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.3),
                  border: isActive
                      ? Border.all(color: Colors.white, width: 3)
                      : null,
                ),
                child: Center(
                  child: isCompleted
                      ? const Icon(
                          Icons.check,
                          color: AppColors.primary,
                          size: 14,
                        )
                      : Text(
                          '${index + 1}',
                          style: AppTypography.labelSmall.copyWith(
                            color: isActive
                                ? AppColors.primary
                                : Colors.white.withValues(alpha: 0.5),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),

              // Connector line
              if (index < totalSteps - 1)
                Expanded(
                  child: AnimatedContainer(
                    duration: AppAnimations.durationNormal,
                    height: 2,
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}

// Password strength indicator
class _PasswordStrengthIndicator extends StatelessWidget {
  final String password;

  const _PasswordStrengthIndicator({required this.password});

  int get strength {
    if (password.isEmpty) return 0;
    int score = 0;
    if (password.length >= 8) score++;
    if (password.contains(RegExp(r'[A-Z]'))) score++;
    if (password.contains(RegExp(r'[0-9]'))) score++;
    if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) score++;
    return score;
  }

  String get strengthText {
    switch (strength) {
      case 0:
        return '';
      case 1:
        return 'Weak';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      case 4:
        return 'Strong';
      default:
        return '';
    }
  }

  Color get strengthColor {
    switch (strength) {
      case 1:
        return AppColors.error;
      case 2:
        return Colors.orange;
      case 3:
        return AppColors.success;
      case 4:
        return AppColors.primary;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(4, (index) {
            return Expanded(
              child: AnimatedContainer(
                duration: AppAnimations.durationFast,
                height: 4,
                margin: EdgeInsets.only(right: index < 3 ? 4 : 0),
                decoration: BoxDecoration(
                  color: index < strength
                      ? strengthColor
                      : Colors.grey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          strengthText,
          style: AppTypography.caption.copyWith(
            color: strengthColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

// Social button
class _SocialButton extends StatelessWidget {
  final String icon;
  final VoidCallback onPressed;

  const _SocialButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Icon(
            PhosphorIcons.googleLogo(PhosphorIconsStyle.fill),
            size: 24,
          ),
        ),
      ),
    );
  }
}
