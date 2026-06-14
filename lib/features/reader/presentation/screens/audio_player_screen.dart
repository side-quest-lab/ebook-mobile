import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_radii.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/reader/domain/entities/chapter.dart';
import 'package:e_book_library/features/reader/presentation/providers/reader_providers.dart';
import 'package:e_book_library/shared/presentation/widgets/app_button.dart';
import 'package:e_book_library/shared/presentation/widgets/empty_state.dart';
import 'package:e_book_library/shared/presentation/widgets/progress_bar.dart';

class AudioPlayerScreen extends ConsumerStatefulWidget {
  const AudioPlayerScreen({super.key, required this.bookId});

  final String bookId;

  @override
  ConsumerState<AudioPlayerScreen> createState() => _AudioPlayerScreenState();
}

class _AudioPlayerScreenState extends ConsumerState<AudioPlayerScreen> {
  bool _initialized = false;

  void _ensureLoaded(List<Chapter> chapters) {
    if (_initialized) return;
    final AudioPlayerState state = ref.read(audioPlayerProvider);
    if (state.bookId == widget.bookId &&
        state.chapters.length == chapters.length) {
      _initialized = true;
      return;
    }
    _initialized = true;
    ref
        .read(audioPlayerProvider.notifier)
        .loadBook(bookId: widget.bookId, chapters: chapters);
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<Chapter>> chaptersAsync =
        ref.watch(chaptersProvider(widget.bookId));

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
        title: const Text('Audiobook', style: AppTypography.titleMd),
      ),
      body: chaptersAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (Object e, StackTrace _) => ErrorStateView(
          title: 'Could not load chapters',
          message: e.toString(),
          onRetry: () => ref.invalidate(chaptersProvider(widget.bookId)),
        ),
        data: (List<Chapter> chapters) {
          if (chapters.isEmpty) {
            return const EmptyState(
              icon: Icons.headphones_outlined,
              title: 'No audio available',
              message: 'This book does not have an audiobook version.',
            );
          }
          _ensureLoaded(chapters);
          return _PlayerBody(bookId: widget.bookId, chapters: chapters);
        },
      ),
    );
  }
}

class _PlayerBody extends ConsumerWidget {
  const _PlayerBody({required this.bookId, required this.chapters});

  final String bookId;
  final List<Chapter> chapters;

  Future<void> _selectChapter(
    WidgetRef ref,
    int index,
    String bookId,
    List<Chapter> chapters,
  ) async {
    await ref
        .read(audioPlayerProvider.notifier)
        .loadBook(bookId: bookId, chapters: chapters, startIndex: index);
    await ref.read(audioPlayerProvider.notifier).play();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AudioPlayerState state = ref.watch(audioPlayerProvider);
    final AudioPlayerController controller =
        ref.read(audioPlayerProvider.notifier);

    final String chapterTitle = state.chapterTitle ??
        (chapters.isNotEmpty ? chapters[state.currentChapterIndex].title : '');
    final double progress = state.duration.inMilliseconds > 0
        ? state.position.inMilliseconds / state.duration.inMilliseconds
        : 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Center(
            child: Container(
              width: 200,
              height: 200,
              decoration: const BoxDecoration(
                color: AppColors.surfaceCard,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.music_note,
                color: AppColors.muted,
                size: 96,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text(
            'Audiobook',
            style: AppTypography.displaySm,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            chapterTitle,
            style: AppTypography.titleMd.copyWith(color: AppColors.muted),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.lg),
          ProgressBar(progress: progress, height: 6),
          const SizedBox(height: AppSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                _formatDuration(state.position),
                style: AppTypography.caption.copyWith(color: AppColors.muted),
              ),
              Text(
                _formatDuration(state.duration),
                style: AppTypography.caption.copyWith(color: AppColors.muted),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              AppButton(
                label: '',
                variant: AppButtonVariant.ghost,
                icon: Icons.skip_previous,
                onPressed: chapters.isEmpty ? null : controller.previousChapter,
              ),
              AppButton(
                label: '',
                variant: AppButtonVariant.ghost,
                icon: Icons.replay_30,
                onPressed: state.duration == Duration.zero
                    ? null
                    : controller.skipBackward,
              ),
              _PlayPauseButton(
                isPlaying: state.isPlaying,
                isLoading: state.isLoading,
                onPressed: () {
                  if (state.isPlaying) {
                    controller.pause();
                  } else {
                    controller.play();
                  }
                },
              ),
              AppButton(
                label: '',
                variant: AppButtonVariant.ghost,
                icon: Icons.forward_30,
                onPressed: state.duration == Duration.zero
                    ? null
                    : controller.skipForward,
              ),
              AppButton(
                label: '',
                variant: AppButtonVariant.ghost,
                icon: Icons.skip_next,
                onPressed: chapters.isEmpty ? null : controller.nextChapter,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'Chapters',
            style: AppTypography.titleSm.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: AppSpacing.sm),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: chapters.length,
            itemBuilder: (BuildContext context, int index) {
              final Chapter chapter = chapters[index];
              final bool isCurrent = index == state.currentChapterIndex &&
                  state.bookId == bookId;
              return _ChapterRow(
                index: index,
                chapter: chapter,
                isCurrent: isCurrent,
                onTap: () => _selectChapter(ref, index, bookId, chapters),
              );
            },
          ),
        ],
      ),
    );
  }

  static String _formatDuration(Duration d) {
    final int minutes = d.inMinutes.remainder(60);
    final int seconds = d.inSeconds.remainder(60);
    final int hours = d.inHours;
    final String mm = minutes.toString().padLeft(2, '0');
    final String ss = seconds.toString().padLeft(2, '0');
    if (hours > 0) {
      return '$hours:$mm:$ss';
    }
    return '$minutes:$ss';
  }
}

class _PlayPauseButton extends StatelessWidget {
  const _PlayPauseButton({
    required this.isPlaying,
    required this.isLoading,
    required this.onPressed,
  });

  final bool isPlaying;
  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 64,
          height: 64,
          child: Center(
            child: isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      color: AppColors.onPrimary,
                      strokeWidth: 2.5,
                    ),
                  )
                : Icon(
                    isPlaying ? Icons.pause : Icons.play_arrow,
                    color: AppColors.onPrimary,
                    size: 32,
                  ),
          ),
        ),
      ),
    );
  }
}

class _ChapterRow extends StatelessWidget {
  const _ChapterRow({
    required this.index,
    required this.chapter,
    required this.isCurrent,
    required this.onTap,
  });

  final int index;
  final Chapter chapter;
  final bool isCurrent;
  final VoidCallback onTap;

  String get _durationLabel {
    if (chapter.durationSeconds <= 0) return '—';
    final int minutes = (chapter.durationSeconds / 60).floor();
    final int seconds = chapter.durationSeconds.remainder(60);
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isCurrent ? AppColors.surfaceSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 32,
              child: Text(
                '${index + 1}',
                style: AppTypography.caption.copyWith(
                  color: isCurrent ? AppColors.primary : AppColors.muted,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                chapter.title,
                style: AppTypography.bodyMd.copyWith(
                  color: isCurrent ? AppColors.primary : AppColors.ink,
                  fontWeight: isCurrent ? FontWeight.w500 : FontWeight.w400,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              _durationLabel,
              style: AppTypography.caption.copyWith(color: AppColors.muted),
            ),
            if (isCurrent) ...<Widget>[
              const SizedBox(width: AppSpacing.xs),
              const Icon(
                Icons.equalizer,
                color: AppColors.primary,
                size: 16,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
