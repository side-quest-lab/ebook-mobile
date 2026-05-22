import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';

class CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isActive;

  const CircleButton({
    required this.icon,
    required this.onTap,
    this.isActive = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.accent
              : Colors.white.withValues(alpha: 0.2),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}

class ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}

class ScannerInstructions extends StatelessWidget {
  const ScannerInstructions({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Text(
                'Position QR code within the frame',
                style: AppTypography.bodyMedium.copyWith(color: Colors.white),
              ),
            )
            .animate(
              onComplete: (controller) => controller.repeat(reverse: true),
            )
            .fadeIn()
            .then()
            .shimmer(
              duration: const Duration(seconds: 2),
              color: Colors.white.withValues(alpha: 0.3),
            ),
      ],
    );
  }
}

class ScannerOverlay extends StatelessWidget {
  final Size screenSize;

  const ScannerOverlay({required this.screenSize, super.key});

  @override
  Widget build(BuildContext context) {
    const scanAreaSize = 280.0;
    final horizontalPadding = (screenSize.width - scanAreaSize) / 2;
    final verticalPadding = (screenSize.height - scanAreaSize) / 2;
    final overlayColor = Colors.black.withValues(alpha: 0.6);

    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: verticalPadding,
          child: Container(color: overlayColor),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: verticalPadding,
          child: Container(color: overlayColor),
        ),
        Positioned(
          top: verticalPadding,
          left: 0,
          width: horizontalPadding,
          height: scanAreaSize,
          child: Container(color: overlayColor),
        ),
        Positioned(
          top: verticalPadding,
          right: 0,
          width: horizontalPadding,
          height: scanAreaSize,
          child: Container(color: overlayColor),
        ),
      ],
    );
  }
}
