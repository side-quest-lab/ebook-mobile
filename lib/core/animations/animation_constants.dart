import 'package:flutter/material.dart';

/// Animation constants and curves for the app
class AppAnimations {
  AppAnimations._();

  // ============================================
  // DURATIONS
  // ============================================

  /// Extra fast - For micro-interactions like ripples, checkmarks
  static const Duration durationXFast = Duration(milliseconds: 100);
  
  /// Fast - For button presses, small state changes
  static const Duration durationFast = Duration(milliseconds: 150);
  
  /// Normal - For most UI transitions
  static const Duration durationNormal = Duration(milliseconds: 300);
  
  /// Medium - For page transitions, larger animations
  static const Duration durationMedium = Duration(milliseconds: 400);
  
  /// Slow - For dramatic reveals, attention-grabbing
  static const Duration durationSlow = Duration(milliseconds: 500);
  
  /// Extra slow - For splash screens, onboarding
  static const Duration durationXSlow = Duration(milliseconds: 700);

  /// Page transition duration
  static const Duration pageTransition = Duration(milliseconds: 350);

  /// Stagger delay for list items
  static const Duration staggerDelay = Duration(milliseconds: 50);

  // ============================================
  // CURVES
  // ============================================

  /// Standard easing - For most animations
  static const Curve standard = Curves.easeInOutCubic;
  
  /// Emphasized easing - For important transitions
  static const Curve emphasized = Curves.easeInOutQuart;
  
  /// Decelerate - For entering elements
  static const Curve decelerate = Curves.easeOutCubic;
  
  /// Accelerate - For exiting elements
  static const Curve accelerate = Curves.easeInCubic;
  
  /// Bounce - For playful interactions
  static const Curve bounce = Curves.elasticOut;
  
  /// Spring - For natural feeling movements
  static const Curve spring = Curves.easeOutBack;
  
  /// Linear - For continuous animations (progress bars, loading)
  static const Curve linear = Curves.linear;

  // Material motion curves
  static const Curve standardEasing = Cubic(0.2, 0, 0, 1);
  static const Curve emphasizedEasing = Cubic(0.2, 0, 0, 1);
  static const Curve emphasizedAccelerate = Cubic(0.3, 0, 0.8, 0.15);
  static const Curve emphasizedDecelerate = Cubic(0.05, 0.7, 0.1, 1);

  // ============================================
  // PHYSICS
  // ============================================

  /// Spring physics for natural bouncy feel
  static const SpringDescription springPhysics = SpringDescription(
    mass: 1.0,
    stiffness: 100.0,
    damping: 10.0,
  );

  /// Tight spring for snappy animations
  static const SpringDescription springTight = SpringDescription(
    mass: 1.0,
    stiffness: 300.0,
    damping: 20.0,
  );

  /// Loose spring for bouncy animations
  static const SpringDescription springLoose = SpringDescription(
    mass: 1.0,
    stiffness: 50.0,
    damping: 5.0,
  );

  // ============================================
  // TRANSFORM VALUES
  // ============================================

  /// Subtle scale for press feedback
  static const double scalePressed = 0.95;
  
  /// Larger scale for hover/focus
  static const double scaleHover = 1.02;
  
  /// Pop scale for attention
  static const double scalePop = 1.1;

  /// Subtle slide offset
  static const Offset slideSubtle = Offset(0, 8);
  
  /// Medium slide offset
  static const Offset slideMedium = Offset(0, 20);
  
  /// Large slide offset
  static const Offset slideLarge = Offset(0, 50);

  // ============================================
  // FADE VALUES
  // ============================================

  static const double fadeOut = 0.0;
  static const double fadeDim = 0.5;
  static const double fadeIn = 1.0;
}

/// Helper class for creating staggered animations
class StaggeredAnimation {
  /// Get delay for item at index in a list
  static Duration getDelay(int index, {Duration interval = AppAnimations.staggerDelay}) {
    return interval * index;
  }

  /// Get animation interval for item at index (for AnimatedList, etc.)
  static Interval getInterval(
    int index, 
    int totalItems, {
    Duration totalDuration = AppAnimations.durationMedium,
    Duration itemDuration = AppAnimations.durationNormal,
  }) {
    final startPercent = (index * AppAnimations.staggerDelay.inMilliseconds) / 
                         totalDuration.inMilliseconds;
    final endPercent = startPercent + 
                       (itemDuration.inMilliseconds / totalDuration.inMilliseconds);
    
    return Interval(
      startPercent.clamp(0.0, 1.0),
      endPercent.clamp(0.0, 1.0),
      curve: AppAnimations.decelerate,
    );
  }
}
