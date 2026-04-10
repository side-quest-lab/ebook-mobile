import 'package:flutter/material.dart';

class AppAnimations {
  AppAnimations._();

  static const Duration durationXFast = Duration(milliseconds: 100);
  static const Duration durationFast = Duration(milliseconds: 150);
  static const Duration durationNormal = Duration(milliseconds: 300);
  static const Duration durationMedium = Duration(milliseconds: 400);
  static const Duration durationSlow = Duration(milliseconds: 500);
  static const Duration durationXSlow = Duration(milliseconds: 700);
  static const Duration pageTransition = Duration(milliseconds: 350);
  static const Duration staggerDelay = Duration(milliseconds: 50);

  static const Curve standard = Curves.easeInOutCubic;
  static const Curve emphasized = Curves.easeInOutQuart;
  static const Curve decelerate = Curves.easeOutCubic;
  static const Curve accelerate = Curves.easeInCubic;
  static const Curve bounce = Curves.elasticOut;
  static const Curve spring = Curves.easeOutBack;
  static const Curve linear = Curves.linear;

  static const Curve standardEasing = Cubic(0.2, 0, 0, 1);
  static const Curve emphasizedEasing = Cubic(0.2, 0, 0, 1);
  static const Curve emphasizedAccelerate = Cubic(0.3, 0, 0.8, 0.15);
  static const Curve emphasizedDecelerate = Cubic(0.05, 0.7, 0.1, 1);

  static const SpringDescription springPhysics = SpringDescription(
    mass: 1.0,
    stiffness: 100.0,
    damping: 10.0,
  );

  static const SpringDescription springTight = SpringDescription(
    mass: 1.0,
    stiffness: 300.0,
    damping: 20.0,
  );

  static const SpringDescription springLoose = SpringDescription(
    mass: 1.0,
    stiffness: 50.0,
    damping: 5.0,
  );

  static const double scalePressed = 0.95;
  static const double scaleHover = 1.02;
  static const double scalePop = 1.1;

  static const Offset slideSubtle = Offset(0, 8);
  static const Offset slideMedium = Offset(0, 20);
  static const Offset slideLarge = Offset(0, 50);

  static const double fadeOut = 0.0;
  static const double fadeDim = 0.5;
  static const double fadeIn = 1.0;
}

class StaggeredAnimation {
  static Duration getDelay(int index, {Duration interval = AppAnimations.staggerDelay}) {
    return interval * index;
  }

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
