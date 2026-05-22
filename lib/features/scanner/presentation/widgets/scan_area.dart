import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:e_book_library/core/theme/app_colors.dart';

class ScanArea extends StatelessWidget {
  final AnimationController controller;
  final bool isScanning;

  const ScanArea({
    required this.controller,
    required this.isScanning,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    const size = 280.0;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          _buildCorner(Alignment.topLeft, 0),
          _buildCorner(Alignment.topRight, math.pi / 2),
          _buildCorner(Alignment.bottomRight, math.pi),
          _buildCorner(Alignment.bottomLeft, -math.pi / 2),
          if (isScanning)
            AnimatedBuilder(
              animation: controller,
              builder: (context, child) {
                return Positioned(
                  top: controller.value * (size - 4),
                  left: 20,
                  right: 20,
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          AppColors.primary.withValues(alpha: 0.8),
                          AppColors.primary,
                          AppColors.primary.withValues(alpha: 0.8),
                          Colors.transparent,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.5),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildCorner(Alignment alignment, double rotation) {
    return Align(
          alignment: alignment,
          child: Transform.rotate(
            angle: rotation,
            child: CustomPaint(
              size: const Size(40, 40),
              painter: _CornerPainter(),
            ),
          ),
        )
        .animate(onComplete: (controller) => controller.repeat(reverse: true))
        .scaleXY(
          begin: 1,
          end: 1.05,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
        );
  }
}

class _CornerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(0, 20)
      ..lineTo(0, 0)
      ..lineTo(20, 0);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
