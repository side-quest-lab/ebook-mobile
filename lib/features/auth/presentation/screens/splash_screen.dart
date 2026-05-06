import 'package:e_book_library/core/router/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/core/animations/animation_constants.dart';
import 'package:e_book_library/features/auth/presentation/providers/auth_providers.dart';
import 'package:e_book_library/shared/presentation/widgets/widgets.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Set transparent status bar with light icons
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
    _navigateToNext();
  }

  Future<void> _navigateToNext() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final tokenStorage = ref.read(tokenStorageProvider);
    final isOnboardingComplete = tokenStorage.isOnboardingComplete();

    if (!isOnboardingComplete) {
      if (mounted) context.go(AppRoutes.onboarding);
      return;
    }

    await ref.read(authProvider.notifier).checkAuth();

    if (!mounted) return;

    final authState = ref
        .read(authProvider)
        .when(
          data: (state) => state,
          loading: () => null,
          error: (err, st) => null,
        );
    if (authState?.isAuthenticated ?? false) {
      context.go(AppRoutes.home);
    } else {
      context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TransparentStatusBarScaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary,
              AppColors.primaryDark,
              Color(0xFF001A0F),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Animated background patterns
            ..._buildBackgroundElements(),

            // Main content
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Logo/Icon
                  _buildLogo(),
                  const SizedBox(height: 24),

                  // App name
                  _buildAppName(),
                  const SizedBox(height: 8),

                  // Tagline
                  _buildTagline(),
                  const SizedBox(height: 48),

                  // Loading indicator
                  _buildLoadingIndicator(),
                ],
              ),
            ),

            // Bottom branding
            _buildBottomBranding(),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildBackgroundElements() {
    return [
      // Floating circles
      Positioned(
        top: -50,
        right: -50,
        child:
            Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.03),
                  ),
                )
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .scale(
                  begin: const Offset(1, 1),
                  end: const Offset(1.2, 1.2),
                  duration: const Duration(seconds: 3),
                ),
      ),
      Positioned(
        bottom: -100,
        left: -100,
        child:
            Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.02),
                  ),
                )
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .scale(
                  begin: const Offset(1, 1),
                  end: const Offset(1.3, 1.3),
                  duration: const Duration(seconds: 4),
                ),
      ),
      // Animated particles
      ...List.generate(6, (i) => _buildParticle(i)),
    ];
  }

  Widget _buildParticle(int index) {
    final positions = [
      const Offset(0.1, 0.2),
      const Offset(0.8, 0.15),
      const Offset(0.2, 0.7),
      const Offset(0.9, 0.6),
      const Offset(0.5, 0.85),
      const Offset(0.7, 0.4),
    ];
    final sizes = [8.0, 6.0, 10.0, 5.0, 7.0, 9.0];

    return Positioned(
      left: MediaQuery.of(context).size.width * positions[index].dx,
      top: MediaQuery.of(context).size.height * positions[index].dy,
      child:
          Container(
                width: sizes[index],
                height: sizes[index],
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accent.withValues(alpha: 0.4),
                ),
              )
              .animate(
                delay: Duration(milliseconds: 200 * index),
                onPlay: (c) => c.repeat(reverse: true),
              )
              .fadeIn(duration: const Duration(seconds: 1))
              .moveY(
                begin: 0,
                end: -20,
                duration: Duration(seconds: 2 + index % 2),
                curve: Curves.easeInOut,
              ),
    );
  }

  Widget _buildLogo() {
    return Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Center(
            child: Icon(
              Icons.auto_stories_rounded,
              size: 64,
              color: AppColors.primary,
            ),
          ),
        )
        .animate()
        .scale(
          begin: const Offset(0, 0),
          end: const Offset(1, 1),
          duration: AppAnimations.durationSlow,
          curve: AppAnimations.spring,
        )
        .then(delay: const Duration(milliseconds: 200))
        .shimmer(
          duration: const Duration(milliseconds: 1500),
          color: Colors.white.withValues(alpha: 0.3),
        );
  }

  Widget _buildAppName() {
    return Text(
          'Library',
          style: AppTypography.displaySmall.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        )
        .animate(delay: const Duration(milliseconds: 400))
        .fadeIn(duration: AppAnimations.durationNormal)
        .slideY(begin: 0.3, end: 0, curve: AppAnimations.decelerate);
  }

  Widget _buildTagline() {
    return Text(
          'Knowledge at Your Fingertips',
          style: AppTypography.bodyLarge.copyWith(
            color: Colors.white.withValues(alpha: 0.8),
            letterSpacing: 0.5,
          ),
        )
        .animate(delay: const Duration(milliseconds: 600))
        .fadeIn(duration: AppAnimations.durationNormal)
        .slideY(begin: 0.3, end: 0, curve: AppAnimations.decelerate);
  }

  Widget _buildLoadingIndicator() {
    return SizedBox(
          width: 32,
          height: 32,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            valueColor: AlwaysStoppedAnimation(
              Colors.white.withValues(alpha: 0.8),
            ),
          ),
        )
        .animate(delay: const Duration(milliseconds: 1000))
        .fadeIn(duration: AppAnimations.durationNormal);
  }

  Widget _buildBottomBranding() {
    return Positioned(
      bottom: 48,
      left: 0,
      right: 0,
      child:
          Column(
                children: [
                  Text(
                    'Powered by',
                    style: AppTypography.caption.copyWith(
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'EBooks Library',
                    style: AppTypography.labelMedium.copyWith(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              )
              .animate(delay: const Duration(milliseconds: 800))
              .fadeIn(duration: AppAnimations.durationNormal),
    );
  }
}
