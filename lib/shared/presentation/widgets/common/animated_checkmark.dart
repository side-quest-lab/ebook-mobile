import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/animations/animation_constants.dart';

class AnimatedCheckmark extends StatelessWidget {
  final double size;
  final Color? color;

  const AnimatedCheckmark({
    super.key,
    this.size = 80,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final checkColor = color ?? AppColors.success;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: checkColor.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.check_rounded,
        size: size * 0.5,
        color: checkColor,
      ),
    )
        .animate()
        .scale(
          begin: const Offset(0, 0),
          end: const Offset(1, 1),
          duration: AppAnimations.durationMedium,
          curve: AppAnimations.spring,
        )
        .then()
        .shake(hz: 2, offset: const Offset(0, -5));
  }
}
