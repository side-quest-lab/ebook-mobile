import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.canvas,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _SpikeMark(color: AppColors.ink, size: 32),
            SizedBox(height: 12),
            Text('e-book library', style: AppTypography.titleLg),
          ],
        ),
      ),
    );
  }
}

class _SpikeMark extends StatelessWidget {
  const _SpikeMark({required this.color, this.size = 16});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _SpikePainter(color)),
    );
  }
}

class _SpikePainter extends CustomPainter {
  _SpikePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = size.width * 0.18
      ..strokeCap = StrokeCap.round;
    final double c = size.width / 2;
    final double r = size.width / 2;
    canvas.drawLine(Offset(c, c - r), Offset(c, c + r), paint);
    canvas.drawLine(Offset(c - r, c), Offset(c + r, c), paint);
    final double d = r * 0.7;
    canvas.drawLine(Offset(c - d, c - d), Offset(c + d, c + d), paint);
    canvas.drawLine(Offset(c - d, c + d), Offset(c + d, c - d), paint);
  }

  @override
  bool shouldRepaint(covariant _SpikePainter old) => old.color != color;
}
