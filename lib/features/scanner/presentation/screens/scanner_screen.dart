import 'dart:math' as math;
import 'package:e_book_library/core/router/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:go_router/go_router.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/shared/presentation/widgets/widgets.dart';
import 'package:e_book_library/shared/data/models/mock_data.dart';
import 'package:e_book_library/shared/domain/entities/entities.dart';

/// QR Scanner screen for borrowing physical books
class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _scanLineController;
  late MobileScannerController _cameraController;
  bool _isFlashOn = false;
  bool _isScanning = true;
  bool _hasScanned = false;

  @override
  void initState() {
    super.initState();
    _scanLineController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _cameraController = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
      torchEnabled: false,
    );
  }

  @override
  void dispose() {
    _scanLineController.dispose();
    _cameraController.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_hasScanned) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final barcode = barcodes.first;
    final code = barcode.rawValue;

    if (code == null || code.isEmpty) return;

    setState(() {
      _hasScanned = true;
      _isScanning = false;
    });

    // Show success feedback
    _showScanSuccess(code);
  }

  void _showScanSuccess(String code) {
    // Get book from QR code
    final book = MockData.getBookByQrCode(code);

    if (book == null) {
      _showErrorDialog('Book not found for this QR code.');
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Success icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.success,
                  size: 48,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Book Found!',
                style: AppTypography.titleLarge.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Book preview card
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Row(
                  children: [
                    // Book cover
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      child: Image.network(
                        book.coverUrl,
                        width: 60,
                        height: 90,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          width: 60,
                          height: 90,
                          color: const Color(0xFFE0E0E0),
                          child: const Icon(
                            Icons.book,
                            color: Color(0xFF9E9E9E),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    // Book info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            book.title,
                            style: AppTypography.titleSmall.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            book.author,
                            style: AppTypography.bodySmall.copyWith(
                              color: const Color(0xFF757575),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          // Format badges
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            children: book.formats.map((format) {
                              return _FormatBadge(format: format);
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xl),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        dialogContext.pop();
                        setState(() {
                          _hasScanned = false;
                          _isScanning = true;
                        });
                      },
                      child: const Text('Scan Again'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        dialogContext.pop();
                        // Navigate to book detail
                        context.push('/books/${book.id}');
                      },
                      child: const Text('View Book'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              dialogContext.pop();
              setState(() {
                _hasScanned = false;
                _isScanning = true;
              });
            },
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  void _toggleFlash() {
    setState(() => _isFlashOn = !_isFlashOn);
    _cameraController.toggleTorch();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;

    return TransparentStatusBarScaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera preview
          MobileScanner(controller: _cameraController, onDetect: _onDetect),

          // Overlay
          _buildScannerOverlay(context, size),

          // Scan area with animation
          Center(
            child: _ScanArea(
              controller: _scanLineController,
              isScanning: _isScanning,
            ),
          ),

          // Top bar
          _buildTopBar(context, theme),

          // Bottom controls
          _buildBottomControls(context, theme),

          // Instructions
          Positioned(
            left: 0,
            right: 0,
            bottom: 200,
            child: _buildInstructions(theme),
          ),
        ],
      ),
    );
  }

  Widget _buildScannerOverlay(BuildContext context, Size size) {
    const scanAreaSize = 280.0;
    final horizontalPadding = (size.width - scanAreaSize) / 2;
    final verticalPadding = (size.height - scanAreaSize) / 2;

    return Stack(
      children: [
        // Top overlay
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: verticalPadding,
          child: Container(color: Colors.black.withValues(alpha: 0.6)),
        ),
        // Bottom overlay
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: verticalPadding,
          child: Container(color: Colors.black.withValues(alpha: 0.6)),
        ),
        // Left overlay
        Positioned(
          top: verticalPadding,
          left: 0,
          width: horizontalPadding,
          height: scanAreaSize,
          child: Container(color: Colors.black.withValues(alpha: 0.6)),
        ),
        // Right overlay
        Positioned(
          top: verticalPadding,
          right: 0,
          width: horizontalPadding,
          height: scanAreaSize,
          child: Container(color: Colors.black.withValues(alpha: 0.6)),
        ),
      ],
    );
  }

  Widget _buildTopBar(BuildContext context, ThemeData theme) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Close button
            _CircleButton(
              icon: PhosphorIcons.x(PhosphorIconsStyle.bold),
              onTap: () => context.go(AppRoutes.home),
            ),

            // Title
            Text(
              'Scan QR Code',
              style: AppTypography.titleMedium.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),

            // Flash toggle
            _CircleButton(
              icon: _isFlashOn
                  ? PhosphorIcons.lightningSlash(PhosphorIconsStyle.fill)
                  : PhosphorIcons.lightning(PhosphorIconsStyle.fill),
              onTap: _toggleFlash,
              isActive: _isFlashOn,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructions(ThemeData theme) {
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

  Widget _buildBottomControls(BuildContext context, ThemeData theme) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          MediaQuery.of(context).padding.bottom + AppSpacing.lg,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, Colors.black.withValues(alpha: 0.8)],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Action buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ActionButton(
                  icon: PhosphorIcons.image(PhosphorIconsStyle.regular),
                  label: 'Gallery',
                  onTap: () {},
                ),
                _ActionButton(
                  icon: PhosphorIcons.clockCounterClockwise(
                    PhosphorIconsStyle.regular,
                  ),
                  label: 'History',
                  onTap: () {},
                ),
                _ActionButton(
                  icon: PhosphorIcons.question(PhosphorIconsStyle.regular),
                  label: 'Help',
                  onTap: () => _showHelpSheet(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showHelpSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          MediaQuery.of(context).padding.bottom + AppSpacing.lg,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'How to Scan',
              style: AppTypography.titleMedium.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const _HelpStep(
              number: 1,
              title: 'Find the QR Code',
              description:
                  'Look for the QR code on the book\'s back cover or inside the front cover.',
            ),
            const _HelpStep(
              number: 2,
              title: 'Position Your Camera',
              description:
                  'Hold your phone steady and align the QR code within the scan area.',
            ),
            const _HelpStep(
              number: 3,
              title: 'Wait for Scan',
              description:
                  'The app will automatically detect and process the QR code.',
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              text: 'Got it',
              onPressed: () => Navigator.pop(context),
              isFullWidth: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _ScanArea extends StatelessWidget {
  final AnimationController controller;
  final bool isScanning;

  const _ScanArea({required this.controller, required this.isScanning});

  @override
  Widget build(BuildContext context) {
    const size = 280.0;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          // Corner decorations
          _buildCorner(Alignment.topLeft, 0),
          _buildCorner(Alignment.topRight, math.pi / 2),
          _buildCorner(Alignment.bottomRight, math.pi),
          _buildCorner(Alignment.bottomLeft, -math.pi / 2),

          // Scan line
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

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isActive;

  const _CircleButton({
    required this.icon,
    required this.onTap,
    this.isActive = false,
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

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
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

class _HelpStep extends StatelessWidget {
  final int number;
  final String title;
  final String description;

  const _HelpStep({
    required this.number,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$number',
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.labelLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: AppTypography.bodySmall.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Badge showing book format (physical, PDF, audiobook)
class _FormatBadge extends StatelessWidget {
  final BookFormat format;

  const _FormatBadge({required this.format});

  @override
  Widget build(BuildContext context) {
    IconData icon;
    String label;
    Color color;

    switch (format) {
      case BookFormat.physical:
        icon = Icons.menu_book_rounded;
        label = 'Book';
        color = AppColors.primary;
      case BookFormat.pdf:
        icon = Icons.picture_as_pdf_rounded;
        label = 'PDF';
        color = Colors.red;
      case BookFormat.audiobook:
        icon = Icons.headphones_rounded;
        label = 'Audio';
        color = Colors.purple;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
