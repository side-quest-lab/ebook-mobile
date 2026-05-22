import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/core/animations/animation_constants.dart';
import 'package:e_book_library/shared/presentation/widgets/widgets.dart';

/// Onboarding screen with parallax illustrations
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<_OnboardingPage> _pages = [
    _OnboardingPage(
      icon: Icons.library_books_rounded,
      title: 'Discover Thousands\nof Books',
      description:
          'Access our vast library of physical books, PDFs, and audiobooks. Find your next favorite read.',
      gradient: [AppColors.primary, AppColors.secondary],
      decorIcon: Icons.menu_book_rounded,
    ),
    _OnboardingPage(
      icon: Icons.smartphone_rounded,
      title: 'Read Anywhere,\nAnytime',
      description:
          'Download books for offline reading. Continue where you left off on any device.',
      gradient: [AppColors.secondary, AppColors.primaryLight],
      decorIcon: Icons.cloud_download_rounded,
    ),
    _OnboardingPage(
      icon: Icons.qr_code_scanner_rounded,
      title: 'Scan & Borrow\nInstantly',
      description:
          'Use QR codes to borrow physical books in seconds. No waiting in line.',
      gradient: [AppColors.primary, AppColors.secondary],
      decorIcon: Icons.book_rounded,
    ),
    _OnboardingPage(
      icon: Icons.insights_rounded,
      title: 'Track Your\nReading Journey',
      description:
          'Set goals, earn achievements, and see your progress with detailed reading stats.',
      gradient: [AppColors.secondary, AppColors.primaryLight],
      decorIcon: Icons.emoji_events_rounded,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: AppAnimations.durationMedium,
        curve: AppAnimations.emphasized,
      );
    } else {
      _finishOnboarding();
    }
  }

  void _finishOnboarding() {
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return TransparentStatusBarScaffold(
      body: Stack(
        children: [
          // Page view
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemCount: _pages.length,
            itemBuilder: (context, index) => _buildPage(_pages[index], index),
          ),

          // Bottom controls
          _buildBottomControls(),

          // Skip button
          _buildSkipButton(),
        ],
      ),
    );
  }

  Widget _buildPage(_OnboardingPage page, int index) {
    final statusBarHeight = MediaQuery.of(context).padding.top;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: page.gradient,
        ),
      ),
      child: Stack(
        children: [
          // Background decorative elements
          _buildBackgroundDecorations(page, index),

          // Content with manual padding
          Padding(
            padding: EdgeInsets.only(
              left: AppSpacing.xl,
              right: AppSpacing.xl,
              top: statusBarHeight,
            ),
            child: Column(
              children: [
                const Spacer(flex: 2),

                // Main icon
                _buildMainIcon(page, index),

                const Spacer(),

                // Title
                Text(
                      page.title,
                      style: AppTypography.displaySmall.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                      textAlign: TextAlign.center,
                    )
                    .animate(
                      key: ValueKey('title-$index'),
                      delay: const Duration(milliseconds: 200),
                    )
                    .fadeIn(duration: AppAnimations.durationNormal)
                    .slideX(begin: 0.1, end: 0),

                const SizedBox(height: AppSpacing.lg),

                // Description
                Text(
                      page.description,
                      style: AppTypography.bodyLarge.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                        height: 1.6,
                      ),
                      textAlign: TextAlign.center,
                    )
                    .animate(
                      key: ValueKey('desc-$index'),
                      delay: const Duration(milliseconds: 300),
                    )
                    .fadeIn(duration: AppAnimations.durationNormal)
                    .slideX(begin: 0.1, end: 0),

                const Spacer(flex: 3),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackgroundDecorations(_OnboardingPage page, int index) {
    return Stack(
      children: [
        // Large circle top right
        Positioned(
          top: -80,
          right: -80,
          child:
              Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  )
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .scale(
                    begin: const Offset(1, 1),
                    end: const Offset(1.1, 1.1),
                    duration: const Duration(seconds: 3),
                  ),
        ),

        // Medium circle bottom left
        Positioned(
          bottom: 100,
          left: -60,
          child:
              Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                  )
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .scale(
                    begin: const Offset(1, 1),
                    end: const Offset(1.2, 1.2),
                    duration: const Duration(seconds: 4),
                  ),
        ),

        // Floating decor icon
        Positioned(
          top: 150,
          right: 40,
          child:
              Icon(
                    page.decorIcon,
                    size: 80,
                    color: Colors.white.withValues(alpha: 0.1),
                  )
                  .animate(
                    key: ValueKey('decor-$index'),
                    onPlay: (c) => c.repeat(reverse: true),
                  )
                  .moveY(
                    begin: 0,
                    end: -15,
                    duration: const Duration(seconds: 2),
                    curve: Curves.easeInOut,
                  )
                  .rotate(
                    begin: -0.05,
                    end: 0.05,
                    duration: const Duration(seconds: 3),
                  ),
        ),
      ],
    );
  }

  Widget _buildMainIcon(_OnboardingPage page, int index) {
    return Container(
          width: 160,
          height: 160,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(40),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 40,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          child: Icon(page.icon, size: 80, color: page.gradient.first),
        )
        .animate(key: ValueKey('icon-$index'))
        .scale(
          begin: const Offset(0.8, 0.8),
          end: const Offset(1, 1),
          duration: AppAnimations.durationMedium,
          curve: AppAnimations.spring,
        )
        .fadeIn();
  }

  Widget _buildBottomControls() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xl,
          MediaQuery.of(context).padding.bottom + AppSpacing.lg,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, Colors.black.withValues(alpha: 0.3)],
          ),
        ),
        child: Row(
          children: [
            // Page indicator
            PageIndicator(
              count: _pages.length,
              currentIndex: _currentPage,
              activeColor: Colors.white,
              inactiveColor: Colors.white.withValues(alpha: 0.4),
            ),

            const Spacer(),

            // Next/Get Started button
            _buildNextButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildNextButton() {
    final isLast = _currentPage == _pages.length - 1;

    return GestureDetector(
      onTap: _nextPage,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(
          horizontal: isLast ? AppSpacing.xl : AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isLast ? AppRadius.md : 100),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.3, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: Text(
                isLast ? 'Get Started' : 'Next',
                key: ValueKey(isLast ? 'get-started' : 'next'),
                style: AppTypography.buttonMedium.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Icon(
                  isLast
                      ? Icons.arrow_forward_rounded
                      : Icons.arrow_forward_rounded,
                  color: AppColors.primary,
                  size: 20,
                )
                .animate(onPlay: (c) => c.repeat())
                .moveX(
                  begin: 0,
                  end: 4,
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeInOut,
                )
                .then()
                .moveX(
                  begin: 4,
                  end: 0,
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeInOut,
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkipButton() {
    if (_currentPage == _pages.length - 1) return const SizedBox.shrink();

    return Positioned(
      top: MediaQuery.of(context).padding.top + AppSpacing.md,
      right: AppSpacing.lg,
      child: TextButton(
        onPressed: _finishOnboarding,
        child: Text(
          'Skip',
          style: AppTypography.labelLarge.copyWith(
            color: Colors.white.withValues(alpha: 0.8),
          ),
        ),
      ).animate().fadeIn(),
    );
  }
}

class _OnboardingPage {
  final IconData icon;
  final String title;
  final String description;
  final List<Color> gradient;
  final IconData decorIcon;

  _OnboardingPage({
    required this.icon,
    required this.title,
    required this.description,
    required this.gradient,
    required this.decorIcon,
  });
}
