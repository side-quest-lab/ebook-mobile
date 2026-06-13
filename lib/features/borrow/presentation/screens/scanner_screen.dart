import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/features/borrow/domain/entities/scan_result.dart';
import 'package:e_book_library/features/borrow/presentation/providers/borrow_providers.dart';

class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
  );
  bool _processing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleDetect(BarcodeCapture capture) async {
    if (_processing) return;
    if (capture.barcodes.isEmpty) return;
    final String? code = capture.barcodes.first.rawValue;
    if (code == null || code.isEmpty) return;

    setState(() => _processing = true);
    await _controller.stop();
    if (!mounted) return;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      final ScanResult result = await ref.read(scanProvider)(code);
      if (!mounted) return;
      context.pushReplacement('/scan-result', extra: result);
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Scan failed: $e')),
      );
      setState(() => _processing = false);
      await _controller.start();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceDark,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.onDark,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.onDark),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Scan Book',
          style: TextStyle(color: AppColors.onDark),
        ),
      ),
      body: Stack(
        children: <Widget>[
          MobileScanner(
            controller: _controller,
            onDetect: _handleDetect,
          ),
          const _ScanOverlay(),
          const Positioned(
            left: 0,
            right: 0,
            bottom: AppSpacing.xl,
            child: Center(
              child: Text(
                'Point camera at QR code',
                style: TextStyle(color: AppColors.onDark),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScanOverlay extends StatelessWidget {
  const _ScanOverlay();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double size = constraints.maxWidth * 0.7;
        return Center(
          child: SizedBox(
            width: size,
            height: size,
            child: CustomPaint(
              painter: _CutoutPainter(
                borderColor: AppColors.onDark,
                overlayColor: Colors.black.withValues(alpha: 0.55),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CutoutPainter extends CustomPainter {
  _CutoutPainter({required this.borderColor, required this.overlayColor});

  final Color borderColor;
  final Color overlayColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect cutout = Offset.zero & size;
    final RRect rounded = RRect.fromRectAndRadius(
      cutout,
      const Radius.circular(20),
    );

    final Path outer = Path()..addRect(Offset.zero & size);
    final Path hole = Path()..addRRect(rounded);
    final Path overlay = Path.combine(PathOperation.difference, outer, hole);

    final Paint overlayPaint = Paint()..color = overlayColor;
    canvas.drawPath(overlay, overlayPaint);

    final Paint borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawRRect(rounded, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _CutoutPainter oldDelegate) =>
      oldDelegate.borderColor != borderColor ||
      oldDelegate.overlayColor != overlayColor;
}
