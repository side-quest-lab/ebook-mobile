import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'dart:io';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/shared/domain/entities/entities.dart';
import 'package:e_book_library/shared/presentation/widgets/widgets.dart';

/// PDF Reader Screen
///
/// Features:
/// - PDF rendering with flutter_pdfview
/// - Reading progress tracking (current page, total pages)
/// - Page navigation (previous/next, page jump, swipe)
/// - Reading progress indicator
/// - Landscape/portrait orientation support
/// - Brightness control
/// - Back button to return to book details
class PDFReaderScreen extends StatefulWidget {
  final Book book;
  final String? pdfUrl;

  const PDFReaderScreen({super.key, required this.book, this.pdfUrl});

  @override
  State<PDFReaderScreen> createState() => _PDFReaderScreenState();
}

class _PDFReaderScreenState extends State<PDFReaderScreen>
    with WidgetsBindingObserver {
  // PDF Controller
  PDFViewController? _pdfViewController;
  bool _isLoading = true;
  String? _errorMessage;
  String? _localPdfPath;

  // Page tracking
  int _currentPage = 0;
  int _totalPages = 0;
  static const int _defaultPage = 0;

  // Reading progress
  double get _readingProgress =>
      _totalPages > 0 ? (_currentPage + 1) / _totalPages : 0.0;

  // Brightness control
  double _brightness = 0.5;

  // UI State
  bool _showControls = true;
  bool _isFullscreen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _setOrientation();
    _loadPdfAsset();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _resetOrientation();
    _saveReadingProgress();
    // Clean up temporary file if it exists
    if (_localPdfPath != null) {
      try {
        File(_localPdfPath!).deleteSync();
      } catch (e) {
        debugPrint('Error deleting temp file: $e');
      }
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _saveReadingProgress();
    }
  }

  // Orientation management
  Future<void> _setOrientation() async {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  Future<void> _resetOrientation() async {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  // Reading progress persistence
  Future<void> _saveReadingProgress() async {
    // TODO: Implement persistent storage (Hive/SharedPreferences)
    debugPrint('Saving progress: ${widget.book.id} - page $_currentPage');
  }

  Future<void> _loadReadingProgress() async {
    // TODO: Implement loading from persistent storage
    debugPrint('Loading progress: ${widget.book.id}');
  }

  // Load PDF from assets if URL is an asset path
  Future<void> _loadPdfAsset() async {
    final pdfUrl = widget.pdfUrl;
    if (pdfUrl == null || pdfUrl.isEmpty) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    // Check if it's an asset path (starts with 'assets/')
    if (pdfUrl.startsWith('assets/')) {
      try {
        // Load from assets and save to temp file
        final data = await rootBundle.load(pdfUrl);
        final tempDir = await getTemporaryDirectory();
        final file = File('${tempDir.path}/${widget.book.id}_temp.pdf');
        await file.writeAsBytes(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        );
        setState(() {
          _localPdfPath = file.path;
        });
        debugPrint('PDF loaded from assets: $_localPdfPath');
      } catch (e) {
        setState(() {
          _errorMessage = 'Failed to load PDF from assets: $e';
          _isLoading = false;
        });
        debugPrint('Error loading PDF from assets: $e');
      }
    }
  }

  // Page navigation
  Future<void> _goToPage(int page) async {
    if (page >= 0 && page < _totalPages && _pdfViewController != null) {
      await _pdfViewController!.setPage(page);
    }
  }

  void _nextPage() {
    if (_currentPage < _totalPages - 1) {
      _goToPage(_currentPage + 1);
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _goToPage(_currentPage - 1);
    }
  }

  // Toggle controls visibility
  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
  }

  // Toggle fullscreen mode
  void _toggleFullscreen() {
    setState(() {
      _isFullscreen = !_isFullscreen;
      if (_isFullscreen) {
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
      } else {
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return TransparentStatusBarScaffold(
      backgroundColor: isDark
          ? const Color(0xFF212121)
          : const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Stack(
          children: [
            // PDF Viewer
            GestureDetector(onTap: _toggleControls, child: _buildPDFViewer()),

            // Top controls
            if (_showControls && !_isFullscreen) _buildTopControls(theme),

            // Bottom controls
            if (_showControls && !_isFullscreen)
              _buildBottomControls(theme, isDark),

            // Loading indicator
            if (_isLoading) _buildLoadingIndicator(),

            // Error message
            if (_errorMessage != null) _buildErrorMessage(),
          ],
        ),
      ),
    );
  }

  Widget _buildPDFViewer() {
    final pdfUrl = widget.pdfUrl;
    if (pdfUrl == null || pdfUrl.isEmpty) {
      return _buildPlaceholder();
    }

    // For asset paths, wait until the file is copied to temp
    if (pdfUrl.startsWith('assets/') && _localPdfPath == null) {
      return const Center(child: CircularProgressIndicator());
    }

    // Use local path if available, otherwise use the original URL
    final filePath = _localPdfPath ?? pdfUrl;

    return PDFView(
      filePath: filePath,
      enableSwipe: true,
      swipeHorizontal: false,
      autoSpacing: true,
      pageFling: true,
      pageSnap: true,
      defaultPage: _defaultPage,
      fitPolicy: FitPolicy.BOTH,
      onRender: (pages) {
        setState(() {
          _totalPages = pages ?? 0;
          _isLoading = false;
        });
        _loadReadingProgress();
      },
      onError: (error) {
        setState(() {
          _errorMessage = error.toString();
          _isLoading = false;
        });
      },
      onPageError: (page, error) {
        debugPrint('Page $page: ${error.toString()}');
      },
      onViewCreated: (PDFViewController pdfViewController) {
        _pdfViewController = pdfViewController;
      },
      onPageChanged: (page, total) {
        if (page != null && total != null) {
          setState(() {
            _currentPage = page;
            _totalPages = total;
          });
        }
      },
    );
  }

  Widget _buildPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            PhosphorIcons.filePdf(PhosphorIconsStyle.duotone),
            size: 80,
            color: const Color(0xFF9E9E9E),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'PDF Not Available',
            style: AppTypography.titleMedium.copyWith(
              color: const Color(0xFF757575),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'This book does not have a PDF file associated with it.',
            style: AppTypography.bodyMedium.copyWith(
              color: const Color(0xFF9E9E9E),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTopControls(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            theme.colorScheme.surface.withValues(alpha: 0.95),
            theme.colorScheme.surface.withValues(alpha: 0.0),
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              // Back button
              IconButton(
                icon: Icon(
                  PhosphorIcons.arrowLeft(PhosphorIconsStyle.regular),
                  size: 24,
                ),
                onPressed: () => Navigator.of(context).pop(),
                tooltip: 'Back',
              ),
              const SizedBox(width: AppSpacing.sm),
              // Book title
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.book.title,
                      style: AppTypography.titleSmall.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (widget.book.author.isNotEmpty)
                      Text(
                        widget.book.author,
                        style: AppTypography.bodySmall.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              // Fullscreen toggle
              IconButton(
                icon: Icon(
                  _isFullscreen
                      ? PhosphorIcons.arrowsIn(PhosphorIconsStyle.regular)
                      : PhosphorIcons.arrowsOut(PhosphorIconsStyle.regular),
                  size: 24,
                ),
                onPressed: _toggleFullscreen,
                tooltip: 'Fullscreen',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomControls(ThemeData theme, bool isDark) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.colorScheme.surface.withValues(alpha: 0.0),
              theme.colorScheme.surface.withValues(alpha: 0.95),
            ],
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Progress bar
              if (_totalPages > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: Column(
                    children: [
                      LinearProgressIndicator(
                        value: _readingProgress,
                        backgroundColor: isDark
                            ? const Color(0xFF616161)
                            : const Color(0xFFE0E0E0),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.primary,
                        ),
                        minHeight: 3,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Page ${_currentPage + 1} of $_totalPages',
                            style: AppTypography.bodySmall.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            '${(_readingProgress * 100).toInt()}% complete',
                            style: AppTypography.bodySmall.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  ),
                ),
              // Navigation controls
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    // Previous page
                    IconButton(
                      icon: Icon(
                        PhosphorIcons.caretLeft(PhosphorIconsStyle.regular),
                        size: 28,
                      ),
                      onPressed: _currentPage > 0 ? _previousPage : null,
                      tooltip: 'Previous Page',
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    // Page jump input
                    Expanded(
                      child: GestureDetector(
                        onTap: _showPageJumpDialog,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest,
                            borderRadius: AppRadius.borderMD,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Page ${_currentPage + 1} / $_totalPages',
                                style: AppTypography.bodyMedium.copyWith(
                                  color: theme.colorScheme.onSurface,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Icon(
                                PhosphorIcons.caretDown(
                                  PhosphorIconsStyle.regular,
                                ),
                                size: 16,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    // Next page
                    IconButton(
                      icon: Icon(
                        PhosphorIcons.caretRight(PhosphorIconsStyle.regular),
                        size: 28,
                      ),
                      onPressed: _currentPage < _totalPages - 1
                          ? _nextPage
                          : null,
                      tooltip: 'Next Page',
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    // Brightness control
                    IconButton(
                      icon: Icon(
                        _brightness > 0.5
                            ? PhosphorIcons.sun(PhosphorIconsStyle.regular)
                            : PhosphorIcons.sunDim(PhosphorIconsStyle.regular),
                        size: 24,
                      ),
                      onPressed: _showBrightnessDialog,
                      tooltip: 'Brightness',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Loading PDF...',
            style: AppTypography.bodyMedium.copyWith(
              color: const Color(0xFF757575),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorMessage() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              PhosphorIcons.warningCircle(PhosphorIconsStyle.regular),
              size: 64,
              color: AppColors.error,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Error Loading PDF',
              style: AppTypography.titleMedium.copyWith(color: AppColors.error),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              _errorMessage ?? 'An unknown error occurred',
              style: AppTypography.bodyMedium.copyWith(
                color: const Color(0xFF757575),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: Icon(PhosphorIcons.arrowLeft(PhosphorIconsStyle.regular)),
              label: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }

  void _showPageJumpDialog() {
    final pageController = TextEditingController(
      text: (_currentPage + 1).toString(),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Jump to Page'),
        content: TextField(
          controller: pageController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Page Number',
            hintText: '1 - $_totalPages',
            suffixText: '/ $_totalPages',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: Navigator.of(context).pop,
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final page = int.tryParse(pageController.text);
              if (page != null && page >= 1 && page <= _totalPages) {
                _goToPage(page - 1);
                Navigator.of(context).pop();
              }
            },
            child: const Text('Go'),
          ),
        ],
      ),
    );
  }

  void _showBrightnessDialog() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Brightness'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _brightness > 0.5
                    ? PhosphorIcons.sun(PhosphorIconsStyle.regular)
                    : PhosphorIcons.sunDim(PhosphorIconsStyle.regular),
                size: 48,
                color: const Color(0xFF757575),
              ),
              const SizedBox(height: AppSpacing.md),
              Slider(
                value: _brightness,
                min: 0.0,
                max: 1.0,
                divisions: 10,
                label: '${(_brightness * 100).toInt()}%',
                onChanged: (value) {
                  setDialogState(() {
                    _brightness = value;
                  });
                },
              ),
              Text(
                '${(_brightness * 100).toInt()}%',
                style: AppTypography.bodyMedium,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: Navigator.of(context).pop,
              child: const Text('Close'),
            ),
            TextButton(
              onPressed: () {
                setDialogState(() {
                  _brightness = 0.5;
                });
              },
              child: const Text('Reset'),
            ),
          ],
        ),
      ),
    );
  }
}
