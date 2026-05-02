import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:e_book_library/core/router/app_router.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/scanner/presentation/widgets/scan_area.dart';
import 'package:e_book_library/features/scanner/presentation/widgets/scanner_controls.dart';
import 'package:e_book_library/features/scanner/presentation/widgets/scan_result_dialog.dart';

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

    final code = capture.barcodes.firstOrNull?.rawValue;
    if (code == null || code.isEmpty) return;

    setState(() {
      _hasScanned = true;
      _isScanning = false;
    });

    ScanResultDialog.showSuccess(context, code);
  }

  void _toggleFlash() {
    setState(() => _isFlashOn = !_isFlashOn);
    _cameraController.toggleTorch();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          MobileScanner(controller: _cameraController, onDetect: _onDetect),
          ScannerOverlay(screenSize: size),
          Center(
            child: ScanArea(
              controller: _scanLineController,
              isScanning: _isScanning,
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleButton(
                    icon: PhosphorIcons.x(PhosphorIconsStyle.bold),
                    onTap: () => context.go(AppRoutes.home),
                  ),
                  Text(
                    'Scan QR Code',
                    style: AppTypography.titleMedium.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  CircleButton(
                    icon: _isFlashOn
                        ? PhosphorIcons.lightningSlash(PhosphorIconsStyle.fill)
                        : PhosphorIcons.lightning(PhosphorIconsStyle.fill),
                    onTap: _toggleFlash,
                    isActive: _isFlashOn,
                  ),
                ],
              ),
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 200,
            child: ScannerInstructions(),
          ),
          Positioned(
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
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ActionButton(
                    icon: PhosphorIcons.image(PhosphorIconsStyle.regular),
                    label: 'Gallery',
                    onTap: () {},
                  ),
                  ActionButton(
                    icon: PhosphorIcons.clockCounterClockwise(
                      PhosphorIconsStyle.regular,
                    ),
                    label: 'History',
                    onTap: () {},
                  ),
                  ActionButton(
                    icon: PhosphorIcons.question(PhosphorIconsStyle.regular),
                    label: 'Help',
                    onTap: () => showModalBottomSheet(
                      context: context,
                      backgroundColor: Colors.transparent,
                      builder: (_) => const HelpSheet(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
