import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'animation_constants.dart';

/// Extension methods for adding common animations to widgets
/// Using flutter_animate for declarative animations
extension AnimatedWidgetExtensions on Widget {
  // ============================================
  // ENTRANCE ANIMATIONS
  // ============================================

  /// Fade in with optional slide up
  Widget fadeInSlideUp({
    Duration? delay,
    Duration? duration,
    double slideOffset = 20,
  }) {
    return animate(delay: delay)
        .fadeIn(
          duration: duration ?? AppAnimations.durationNormal,
          curve: AppAnimations.decelerate,
        )
        .slideY(
          begin: slideOffset / 100,
          end: 0,
          duration: duration ?? AppAnimations.durationNormal,
          curve: AppAnimations.decelerate,
        );
  }

  /// Fade in with scale
  Widget fadeInScale({
    Duration? delay,
    Duration? duration,
    double beginScale = 0.8,
  }) {
    return animate(delay: delay)
        .fadeIn(
          duration: duration ?? AppAnimations.durationNormal,
          curve: AppAnimations.decelerate,
        )
        .scale(
          begin: Offset(beginScale, beginScale),
          end: const Offset(1, 1),
          duration: duration ?? AppAnimations.durationNormal,
          curve: AppAnimations.emphasized,
        );
  }

  /// Slide in from left
  Widget slideInFromLeft({Duration? delay, Duration? duration}) {
    return animate(delay: delay)
        .fadeIn(duration: duration ?? AppAnimations.durationNormal)
        .slideX(
          begin: -0.2,
          end: 0,
          duration: duration ?? AppAnimations.durationNormal,
          curve: AppAnimations.decelerate,
        );
  }

  /// Slide in from right
  Widget slideInFromRight({Duration? delay, Duration? duration}) {
    return animate(delay: delay)
        .fadeIn(duration: duration ?? AppAnimations.durationNormal)
        .slideX(
          begin: 0.2,
          end: 0,
          duration: duration ?? AppAnimations.durationNormal,
          curve: AppAnimations.decelerate,
        );
  }

  /// Bounce in animation
  Widget bounceIn({Duration? delay, Duration? duration}) {
    return animate(delay: delay)
        .fadeIn(duration: duration ?? AppAnimations.durationNormal)
        .scale(
          begin: const Offset(0.5, 0.5),
          end: const Offset(1, 1),
          duration: duration ?? AppAnimations.durationMedium,
          curve: AppAnimations.spring,
        );
  }

  // ============================================
  // INTERACTION ANIMATIONS
  // ============================================

  /// Press feedback animation
  Widget pressable({
    double scale = AppAnimations.scalePressed,
    Duration duration = AppAnimations.durationFast,
  }) {
    return animate(
      onPlay: (controller) => controller.forward(),
      onComplete: (controller) => controller.reverse(),
    ).scale(
      begin: const Offset(1, 1),
      end: Offset(scale, scale),
      duration: duration,
      curve: AppAnimations.emphasized,
    );
  }

  /// Shimmer loading effect
  Widget shimmerLoading({
    Color? baseColor,
    Color? highlightColor,
    Duration? duration,
  }) {
    return animate(onPlay: (c) => c.repeat())
        .shimmer(
          duration: duration ?? const Duration(milliseconds: 1500),
          color: highlightColor ?? Colors.white.withValues(alpha: 0.3),
        );
  }

  /// Pulse animation for attention
  Widget pulse({
    double scale = 1.05,
    Duration? duration,
  }) {
    return animate(onPlay: (c) => c.repeat(reverse: true))
        .scale(
          begin: const Offset(1, 1),
          end: Offset(scale, scale),
          duration: duration ?? const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
        );
  }

  /// Shake animation for errors
  Widget shake({Duration? delay}) {
    return animate(delay: delay)
        .shake(
          hz: 4,
          offset: const Offset(10, 0),
          duration: AppAnimations.durationMedium,
        );
  }

  // ============================================
  // STAGGERED ANIMATIONS
  // ============================================

  /// Staggered fade in for list items
  Widget staggeredFadeIn(int index, {Duration? itemDelay}) {
    final delay = (itemDelay ?? AppAnimations.staggerDelay) * index;
    return fadeInSlideUp(delay: delay);
  }

  /// Staggered scale in for grid items
  Widget staggeredScaleIn(int index, {Duration? itemDelay}) {
    final delay = (itemDelay ?? AppAnimations.staggerDelay) * index;
    return fadeInScale(delay: delay);
  }
}

/// Animated visibility with custom transitions
class AnimatedVisibilityWidget extends StatelessWidget {
  final bool visible;
  final Widget child;
  final Duration duration;
  final Curve curve;

  const AnimatedVisibilityWidget({
    super.key,
    required this.visible,
    required this.child,
    this.duration = AppAnimations.durationNormal,
    this.curve = AppAnimations.standard,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: curve,
      switchOutCurve: curve,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SizeTransition(
            sizeFactor: animation,
            child: child,
          ),
        );
      },
      child: visible ? child : const SizedBox.shrink(),
    );
  }
}

/// Animated counter for stats
class AnimatedCounter extends StatelessWidget {
  final int value;
  final TextStyle? style;
  final Duration duration;
  final String? prefix;
  final String? suffix;

  const AnimatedCounter({
    super.key,
    required this.value,
    this.style,
    this.duration = AppAnimations.durationSlow,
    this.prefix,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: value),
      duration: duration,
      curve: AppAnimations.decelerate,
      builder: (context, value, child) {
        return Text(
          '${prefix ?? ''}$value${suffix ?? ''}',
          style: style,
        );
      },
    );
  }
}

/// Animated progress indicator with spring physics
class AnimatedProgressBar extends StatelessWidget {
  final double progress;
  final Color? color;
  final Color? backgroundColor;
  final double height;
  final BorderRadius? borderRadius;
  final Duration duration;

  const AnimatedProgressBar({
    super.key,
    required this.progress,
    this.color,
    this.backgroundColor,
    this.height = 8,
    this.borderRadius,
    this.duration = AppAnimations.durationMedium,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveColor = color ?? theme.colorScheme.primary;
    final effectiveBgColor = backgroundColor ?? theme.colorScheme.surfaceContainerHighest;
    final effectiveRadius = borderRadius ?? BorderRadius.circular(height / 2);

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: effectiveBgColor,
        borderRadius: effectiveRadius,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              AnimatedContainer(
                duration: duration,
                curve: AppAnimations.spring,
                width: constraints.maxWidth * progress.clamp(0.0, 1.0),
                height: height,
                decoration: BoxDecoration(
                  color: effectiveColor,
                  borderRadius: effectiveRadius,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Animated icon that morphs between two icons
class AnimatedMorphIcon extends StatelessWidget {
  final bool isActive;
  final IconData activeIcon;
  final IconData inactiveIcon;
  final Color? activeColor;
  final Color? inactiveColor;
  final double size;
  final Duration duration;

  const AnimatedMorphIcon({
    super.key,
    required this.isActive,
    required this.activeIcon,
    required this.inactiveIcon,
    this.activeColor,
    this.inactiveColor,
    this.size = 24,
    this.duration = AppAnimations.durationNormal,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveActiveColor = activeColor ?? theme.colorScheme.primary;
    final effectiveInactiveColor = inactiveColor ?? theme.colorScheme.onSurfaceVariant;

    return AnimatedSwitcher(
      duration: duration,
      transitionBuilder: (child, animation) {
        return ScaleTransition(
          scale: animation,
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
      },
      child: Icon(
        isActive ? activeIcon : inactiveIcon,
        key: ValueKey(isActive),
        color: isActive ? effectiveActiveColor : effectiveInactiveColor,
        size: size,
      ),
    );
  }
}
