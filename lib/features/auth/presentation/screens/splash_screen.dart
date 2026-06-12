import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/auth_state.dart';
import '../providers/auth_provider.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<AuthState> state = ref.watch(authStateProvider);
    final bool isLoading = state.isLoading || state.isReloading;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const _SpikeMark(color: AppColors.ink, size: 32),
            const SizedBox(height: 12),
            const Text('e-book library', style: AppTypography.titleLg),
            if (isLoading) ...<Widget>[
              const SizedBox(height: 24),
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.muted,
                ),
              ),
            ],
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
