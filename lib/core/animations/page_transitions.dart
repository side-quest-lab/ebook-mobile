import 'package:flutter/material.dart';
import 'package:animations/animations.dart';
import 'animation_constants.dart';

/// Custom page transitions following Material motion guidelines
class AppPageTransitions {
  AppPageTransitions._();

  // ============================================
  // FADE THROUGH (Navigation rail, tabs)
  // ============================================
  
  /// Fade through transition for navigation changes
  static Widget fadeThroughTransition(
    Widget child,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return FadeThroughTransition(
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      child: child,
    );
  }

  // ============================================
  // SHARED AXIS (Related content)
  // ============================================

  /// Horizontal shared axis - for stepping through pages
  static Route<T> sharedAxisHorizontal<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return SharedAxisTransition(
          animation: animation,
          secondaryAnimation: secondaryAnimation,
          transitionType: SharedAxisTransitionType.horizontal,
          child: child,
        );
      },
      transitionDuration: AppAnimations.pageTransition,
      reverseTransitionDuration: AppAnimations.pageTransition,
    );
  }

  /// Vertical shared axis - for going deeper in hierarchy
  static Route<T> sharedAxisVertical<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return SharedAxisTransition(
          animation: animation,
          secondaryAnimation: secondaryAnimation,
          transitionType: SharedAxisTransitionType.vertical,
          child: child,
        );
      },
      transitionDuration: AppAnimations.pageTransition,
      reverseTransitionDuration: AppAnimations.pageTransition,
    );
  }

  /// Scaled shared axis - for zooming into content
  static Route<T> sharedAxisScaled<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return SharedAxisTransition(
          animation: animation,
          secondaryAnimation: secondaryAnimation,
          transitionType: SharedAxisTransitionType.scaled,
          child: child,
        );
      },
      transitionDuration: AppAnimations.pageTransition,
      reverseTransitionDuration: AppAnimations.pageTransition,
    );
  }

  // ============================================
  // CONTAINER TRANSFORM (Opening a card)
  // ============================================

  /// Creates an OpenContainer widget for seamless card-to-page transitions
  static Widget containerTransform({
    required Widget closedBuilder,
    required Widget openBuilder,
    Color? closedColor,
    Color? openColor,
    ShapeBorder? closedShape,
    double closedElevation = 0,
    double openElevation = 0,
    VoidCallback? onClosed,
  }) {
    return OpenContainer(
      transitionType: ContainerTransitionType.fadeThrough,
      transitionDuration: AppAnimations.pageTransition,
      openBuilder: (context, action) => openBuilder,
      closedBuilder: (context, action) => closedBuilder,
      closedColor: closedColor ?? Colors.transparent,
      openColor: openColor ?? Colors.transparent,
      closedShape: closedShape ?? const RoundedRectangleBorder(),
      closedElevation: closedElevation,
      openElevation: openElevation,
      onClosed: onClosed != null ? (_) => onClosed() : null,
    );
  }

  // ============================================
  // FADE SCALE (Dialogs, FAB)
  // ============================================

  /// Fade scale route for modals/dialogs
  static Route<T> fadeScale<T>(Widget page) {
    return PageRouteBuilder<T>(
      opaque: false,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeScaleTransition(
          animation: animation,
          child: child,
        );
      },
      transitionDuration: AppAnimations.durationNormal,
      reverseTransitionDuration: AppAnimations.durationFast,
    );
  }

  // ============================================
  // CUSTOM TRANSITIONS
  // ============================================

  /// Slide up transition - for bottom sheets, modals
  static Route<T> slideUp<T>(Widget page) {
    return PageRouteBuilder<T>(
      opaque: false,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final offsetAnimation = Tween<Offset>(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: animation,
          curve: AppAnimations.emphasized,
        ));

        final fadeAnimation = Tween<double>(
          begin: 0.0,
          end: 1.0,
        ).animate(CurvedAnimation(
          parent: animation,
          curve: const Interval(0.0, 0.5),
        ));

        return FadeTransition(
          opacity: fadeAnimation,
          child: SlideTransition(
            position: offsetAnimation,
            child: child,
          ),
        );
      },
      transitionDuration: AppAnimations.durationMedium,
      reverseTransitionDuration: AppAnimations.durationNormal,
    );
  }

  /// Slide from right - iOS style navigation
  static Route<T> slideFromRight<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final offsetAnimation = Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: animation,
          curve: AppAnimations.emphasized,
        ));

        final secondaryOffset = Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(-0.3, 0),
        ).animate(CurvedAnimation(
          parent: secondaryAnimation,
          curve: AppAnimations.emphasized,
        ));

        return SlideTransition(
          position: secondaryOffset,
          child: SlideTransition(
            position: offsetAnimation,
            child: child,
          ),
        );
      },
      transitionDuration: AppAnimations.pageTransition,
      reverseTransitionDuration: AppAnimations.pageTransition,
    );
  }

  /// Hero-like expand transition
  static Route<T> expand<T>(Widget page, {Alignment alignment = Alignment.center}) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final scaleAnimation = Tween<double>(
          begin: 0.8,
          end: 1.0,
        ).animate(CurvedAnimation(
          parent: animation,
          curve: AppAnimations.emphasized,
        ));

        final fadeAnimation = Tween<double>(
          begin: 0.0,
          end: 1.0,
        ).animate(CurvedAnimation(
          parent: animation,
          curve: const Interval(0.0, 0.6),
        ));

        return FadeTransition(
          opacity: fadeAnimation,
          child: ScaleTransition(
            scale: scaleAnimation,
            alignment: alignment,
            child: child,
          ),
        );
      },
      transitionDuration: AppAnimations.durationMedium,
      reverseTransitionDuration: AppAnimations.durationNormal,
    );
  }
}

/// Extension on BuildContext for easy navigation with transitions
extension NavigationExtensions on BuildContext {
  /// Navigate with fade through
  Future<T?> pushFadeThrough<T>(Widget page) {
    return Navigator.of(this).push(AppPageTransitions.sharedAxisScaled(page));
  }

  /// Navigate with shared axis horizontal
  Future<T?> pushSharedAxisHorizontal<T>(Widget page) {
    return Navigator.of(this).push(AppPageTransitions.sharedAxisHorizontal(page));
  }

  /// Navigate with shared axis vertical
  Future<T?> pushSharedAxisVertical<T>(Widget page) {
    return Navigator.of(this).push(AppPageTransitions.sharedAxisVertical(page));
  }

  /// Navigate with slide up (modal style)
  Future<T?> pushSlideUp<T>(Widget page) {
    return Navigator.of(this).push(AppPageTransitions.slideUp(page));
  }

  /// Navigate with slide from right (iOS style)
  Future<T?> pushSlideRight<T>(Widget page) {
    return Navigator.of(this).push(AppPageTransitions.slideFromRight(page));
  }

  /// Navigate with expand animation
  Future<T?> pushExpand<T>(Widget page, {Alignment alignment = Alignment.center}) {
    return Navigator.of(this).push(AppPageTransitions.expand(page, alignment: alignment));
  }
}
