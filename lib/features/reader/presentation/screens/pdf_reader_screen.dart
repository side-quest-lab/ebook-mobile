import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:e_book_library/core/router/app_routes.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/library/domain/entities/reading_status.dart';
import 'package:e_book_library/features/reader/presentation/providers/reader_providers.dart';
import 'package:e_book_library/features/reader/presentation/providers/reader_session_provider.dart';
import 'package:e_book_library/features/library/presentation/providers/library_providers.dart';
import 'package:e_book_library/shared/presentation/widgets/empty_state.dart';
import 'package:e_book_library/shared/presentation/widgets/progress_bar.dart';

class PdfReaderScreen extends ConsumerStatefulWidget {
  const PdfReaderScreen({super.key, required this.bookId});

  final String bookId;

  @override
  ConsumerState<PdfReaderScreen> createState() => _PdfReaderScreenState();
}

class _PdfReaderScreenState extends ConsumerState<PdfReaderScreen> {
  static const Duration _sessionFlushDelay = Duration(seconds: 5);

  int _currentPage = 0;
  int _totalPages = 0;
  bool _finished = false;
  Timer? _saveDebounce;
  Timer? _sessionFlushDebounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(readingSessionProvider.notifier).start(widget.bookId);
    });
  }

  @override
  void dispose() {
    _saveDebounce?.cancel();
    _sessionFlushDebounce?.cancel();
    _saveFinalProgress();
    ref.read(readingSessionProvider.notifier).pause();
    super.dispose();
  }

  void _debounceSave(int page, int total) {
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(seconds: 2), () {
      _persistProgress(page, total);
    });
  }

  void _debounceFlushSession() {
    _sessionFlushDebounce?.cancel();
    _sessionFlushDebounce = Timer(_sessionFlushDelay, () {
      ref.read(readingSessionProvider.notifier).flushNow();
    });
  }

  void _saveFinalProgress() {
    if (_totalPages <= 0) return;
    _persistProgress(_currentPage, _totalPages);
  }

  void _persistProgress(int page, int total) {
    if (total <= 0) return;
    final double percent = ((page + 1) / total).clamp(0.0, 1.0);
    final Future<void> Function({
      required String bookId,
      int? currentPage,
      int? currentChapter,
      double? progressPercent,
      int? durationSeconds,
      String? status,
    }) save = ref.read(upsertReadingProgressProvider);
    unawaited(
      save(
        bookId: widget.bookId,
        currentPage: page + 1,
        progressPercent: percent,
      ),
    );
  }

  Future<void> _markFinished() async {
    if (_finished || _totalPages <= 0) return;
    setState(() => _finished = true);
    final Future<void> Function({
      required String bookId,
      int? currentPage,
      int? currentChapter,
      double? progressPercent,
      int? durationSeconds,
      String? status,
    }) save = ref.read(upsertReadingProgressProvider);
    try {
      await save(
        bookId: widget.bookId,
        currentPage: _totalPages,
        progressPercent: 1.0,
        status: ReadingStatus.finished.wire,
      );
    } on Object {
      if (mounted) setState(() => _finished = false);
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<dynamic> pdfAsync = ref.watch(
      pdfUrlProvider(widget.bookId),
    );

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.ink),
          onPressed: () => context.pop(),
        ),
        title: const Text('Reader', style: AppTypography.titleMd),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.headphones_outlined, color: AppColors.ink),
            tooltip: 'Audiobook',
            onPressed: () => context.push(AppRoutes.audioPlayer(widget.bookId)),
          ),
        ],
      ),
      body: pdfAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (Object e, StackTrace _) => ErrorStateView(
          title: 'Could not load book',
          message: e.toString(),
          onRetry: () => ref.invalidate(pdfUrlProvider(widget.bookId)),
        ),
        data: (dynamic presigned) {
          return Column(
            children: <Widget>[
              Expanded(
                child: PDFView(
                  filePath: presigned.url as String,
                  enableSwipe: true,
                  autoSpacing: true,
                  pageFling: true,
                  onRender: (int? pages) {
                    if (!mounted) return;
                    setState(() {
                      _totalPages = pages ?? 0;
                    });
                  },
                  onPageChanged: (int? page, int? total) {
                    if (page == null) return;
                    if (!mounted) return;
                    setState(() {
                      _currentPage = page;
                    });
                    _debounceSave(page, total ?? 0);
                    _debounceFlushSession();
                    if (!_finished &&
                        total != null &&
                        total > 0 &&
                        page >= total - 1) {
                      unawaited(_markFinished());
                    }
                  },
                ),
              ),
              _BottomBar(
                currentPage: _currentPage,
                totalPages: _totalPages,
                finished: _finished,
                onMarkFinished: _markFinished,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.currentPage,
    required this.totalPages,
    required this.finished,
    required this.onMarkFinished,
  });

  final int currentPage;
  final int totalPages;
  final bool finished;
  final Future<void> Function() onMarkFinished;

  @override
  Widget build(BuildContext context) {
    final double progress = totalPages > 0
        ? (currentPage + 1) / totalPages
        : 0.0;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.canvas,
        border: Border(
          top: BorderSide(color: AppColors.hairlineSoft, width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ProgressBar(progress: progress),
            const SizedBox(height: AppSpacing.xs),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  'Page ${currentPage + 1}',
                  style: AppTypography.bodySm.copyWith(color: AppColors.muted),
                ),
                Text(
                  ' / ',
                  style: AppTypography.bodySm.copyWith(color: AppColors.muted),
                ),
                Text(
                  totalPages > 0 ? '$totalPages' : '—',
                  style: AppTypography.bodySm.copyWith(color: AppColors.muted),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                key: const ValueKey<String>('mark-finished-button'),
                onPressed: (finished || totalPages <= 0)
                    ? null
                    : () => onMarkFinished(),
                icon: Icon(
                  finished ? Icons.check_circle : Icons.flag_outlined,
                  size: 18,
                  color: finished ? AppColors.success : AppColors.primary,
                ),
                label: Text(
                  finished ? 'Marked finished' : 'Mark as finished',
                  style: AppTypography.bodySm.copyWith(
                    color: finished ? AppColors.success : AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
