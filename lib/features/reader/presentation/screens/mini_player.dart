import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:e_book_library/core/router/app_routes.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_radii.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/reader/presentation/providers/reader_providers.dart';

class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AudioPlayerState state = ref.watch(audioPlayerProvider);
    if (state.bookId == null || state.chapters.isEmpty) {
      return const SizedBox.shrink();
    }

    final AudioPlayerController controller =
        ref.read(audioPlayerProvider.notifier);

    return Material(
      color: AppColors.surfaceDark,
      child: InkWell(
        onTap: () => context.push(AppRoutes.audioPlayer(state.bookId!)),
        child: Container(
          height: 64,
          decoration: const BoxDecoration(
            color: AppColors.surfaceDark,
            border: Border(
              top: BorderSide(
                color: AppColors.surfaceDarkElevated,
                width: 1,
              ),
            ),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                ),
                child: const Icon(
                  Icons.music_note,
                  color: AppColors.onPrimary,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      state.chapterTitle ?? 'Audiobook',
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.onDark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _statusLabel(state),
                      style: AppTypography.caption.copyWith(
                        color: AppColors.onDarkSoft,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  state.isPlaying ? Icons.pause : Icons.play_arrow,
                  color: AppColors.onDark,
                ),
                onPressed: () {
                  if (state.isPlaying) {
                    controller.pause();
                  } else {
                    controller.play();
                  }
                },
              ),
              IconButton(
                icon: const Icon(
                  Icons.close,
                  color: AppColors.onDark,
                ),
                onPressed: controller.stop,
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _statusLabel(AudioPlayerState state) {
    if (state.isLoading) return 'Loading...';
    if (state.isPlaying) return 'Playing';
    return 'Paused';
  }
}
