import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:e_book_library/core/router/app_routes.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_radii.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/library/domain/entities/continue_reading_item.dart';
import 'package:e_book_library/features/library/presentation/providers/library_providers.dart';
import 'package:e_book_library/shared/presentation/widgets/app_button.dart';
import 'package:e_book_library/shared/presentation/widgets/empty_state.dart';
import 'package:e_book_library/shared/presentation/widgets/progress_bar.dart';
import 'package:e_book_library/shared/presentation/widgets/shimmer_loading.dart';

class ContinueReadingScreen extends ConsumerWidget {
  const ContinueReadingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<ContinueReadingItem>> continueReading =
        ref.watch(continueReadingProvider);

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
        title: const Text('Continue Reading', style: AppTypography.titleMd),
      ),
      body: continueReading.when(
        loading: () => ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: 4,
          separatorBuilder: (BuildContext context, int index) =>
              const SizedBox(height: AppSpacing.md),
          itemBuilder: (BuildContext context, int index) {
            return Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(AppRadii.lg),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  ShimmerLoading(width: 80, height: 110),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        ShimmerLoading(height: 16, width: 180),
                        SizedBox(height: 8),
                        ShimmerLoading(height: 12, width: 120),
                        SizedBox(height: 12),
                        ShimmerLoading(height: 4),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        error: (Object error, StackTrace stackTrace) => ErrorStateView(
          title: 'Failed to load books',
          message: error.toString(),
          onRetry: () => ref.invalidate(continueReadingProvider),
        ),
        data: (List<ContinueReadingItem> items) {
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.menu_book,
              title: 'No books in progress',
              message: 'Start reading a book to see it here',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: items.length,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(height: AppSpacing.md),
            itemBuilder: (BuildContext context, int index) {
              final ContinueReadingItem item = items[index];
              return _ContinueReadingCard(item: item);
            },
          );
        },
      ),
    );
  }
}

class _ContinueReadingCard extends ConsumerWidget {
  const _ContinueReadingCard({required this.item});

  final ContinueReadingItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final double progressFraction = (item.progressPercent / 100.0).clamp(
      0.0,
      1.0,
    );

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 80,
                height: 110,
                decoration: BoxDecoration(
                  color: AppColors.surfaceSoft,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                ),
                child: item.coverUrl != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadii.sm),
                        child: Image.network(
                          item.coverUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (
                            BuildContext context,
                            Object error,
                            StackTrace? stackTrace,
                          ) {
                            return const Center(
                              child: Icon(
                                Icons.book,
                                color: AppColors.muted,
                                size: 24,
                              ),
                            );
                          },
                        ),
                      )
                    : const Center(
                        child: Icon(
                          Icons.book,
                          color: AppColors.muted,
                          size: 24,
                        ),
                      ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      item.title,
                      style: AppTypography.titleMd,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'by ${item.author}',
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.muted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (item.lastReadAt != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: <Widget>[
                          const Icon(
                            Icons.access_time,
                            size: 12,
                            color: AppColors.muted,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              'Last read ${item.lastReadAt}',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.muted,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (item.description != null && item.description!.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Text(
              item.description!,
              style: AppTypography.bodySm.copyWith(
                color: AppColors.body,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Page ${item.currentPage}${item.totalPages > 0 ? ' of ${item.totalPages}' : ''}',
                style: AppTypography.caption.copyWith(
                  color: AppColors.muted,
                ),
              ),
              Text(
                '${item.progressPercent.toInt()}% read',
                style: AppTypography.caption.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ProgressBar(progress: progressFraction, height: 6),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Resume',
            icon: Icons.menu_book,
            expand: true,
            onPressed: () => context.push(AppRoutes.pdfReader(item.bookId)),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Remove from library',
            variant: AppButtonVariant.ghost,
            expand: true,
            onPressed: () async {
              final Future<void> Function(String, {required String shelfType})
                  remove =
                  ref.read(removeFromLibraryProvider);
              await remove(item.bookId, shelfType: 'reading');
            },
          ),
        ],
      ),
    );
  }
}
