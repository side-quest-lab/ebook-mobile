import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:e_book_library/core/router/app_routes.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_radii.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/library/domain/entities/continue_reading_item.dart';
import 'package:e_book_library/features/library/domain/entities/user_library_item.dart';
import 'package:e_book_library/features/library/presentation/providers/library_providers.dart';
import 'package:e_book_library/shared/presentation/widgets/empty_state.dart';
import 'package:e_book_library/shared/presentation/widgets/progress_bar.dart';
import 'package:e_book_library/shared/presentation/widgets/shimmer_loading.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  static const List<({String shelf, String label})> _tabs =
      <({String shelf, String label})>[
    (shelf: 'reading', label: 'Reading'),
    (shelf: 'finished', label: 'Finished'),
    (shelf: 'want_to_read', label: 'Want to Read'),
    (shelf: 'favorites', label: 'Favorites'),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<ContinueReadingItem>> continueReading =
        ref.watch(continueReadingProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text('My Library', style: AppTypography.titleMd),
      ),
      body: Column(
        children: <Widget>[
          continueReading.when(
            loading: () => const SizedBox.shrink(),
            error: (Object error, StackTrace stackTrace) =>
                const SizedBox.shrink(),
            data: (List<ContinueReadingItem> items) {
              if (items.isEmpty) {
                return const SizedBox.shrink();
              }
              return _ContinueReadingRow(items: items.take(3).toList());
            },
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.hairline, width: 1),
              ),
            ),
            child: TabBar(
              controller: _tabController,
              labelColor: AppColors.ink,
              unselectedLabelColor: AppColors.muted,
              indicatorColor: AppColors.primary,
              indicatorWeight: 2,
              labelStyle: AppTypography.navLink,
              unselectedLabelStyle: AppTypography.navLink,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: _tabs
                  .map((({String shelf, String label}) t) =>
                      Tab(text: t.label))
                  .toList(),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: _tabs
                  .map((({String shelf, String label}) t) =>
                      _LibraryShelfView(shelfType: t.shelf))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContinueReadingRow extends StatelessWidget {
  const _ContinueReadingRow({required this.items});

  final List<ContinueReadingItem> items;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              const Text('Continue Reading', style: AppTypography.titleSm),
              InkWell(
                onTap: () => context.push(AppRoutes.continueReading),
                borderRadius: BorderRadius.circular(AppRadii.sm),
                child: const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: AppSpacing.xxs,
                  ),
                  child: Text(
                    'See all',
                    style: AppTypography.navLink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 160,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (BuildContext context, int index) =>
                  const SizedBox(width: AppSpacing.sm),
              itemBuilder: (BuildContext context, int index) {
                final ContinueReadingItem item = items[index];
                return _ContinueReadingCard(item: item);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ContinueReadingCard extends StatelessWidget {
  const _ContinueReadingCard({required this.item});

  final ContinueReadingItem item;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push(AppRoutes.continueReading),
      borderRadius: BorderRadius.circular(AppRadii.sm),
      child: SizedBox(
        width: 72,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Container(
              width: 72,
              height: 96,
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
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
                              size: 20,
                            ),
                          );
                        },
                      ),
                    )
                  : const Center(
                      child: Icon(
                        Icons.book,
                        color: AppColors.muted,
                        size: 20,
                      ),
                    ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              item.title,
              style: AppTypography.caption,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.xxs),
            ProgressBar(progress: item.progressPercent / 100.0, height: 3),
          ],
        ),
      ),
    );
  }
}

class _LibraryShelfView extends ConsumerWidget {
  const _LibraryShelfView({required this.shelfType});

  final String shelfType;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<UserLibraryItem>> library =
        ref.watch(libraryProvider(shelfType));

    return library.when(
      loading: () => ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: 6,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(height: AppSpacing.md),
        itemBuilder: (BuildContext context, int index) {
          return const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ShimmerLoading(width: 60, height: 80),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    ShimmerLoading(height: 14),
                    SizedBox(height: 8),
                    ShimmerLoading(width: 120, height: 12),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      error: (Object error, StackTrace stackTrace) => ErrorStateView(
        title: 'Failed to load library',
        message: error.toString(),
        onRetry: () => ref.invalidate(libraryProvider(shelfType)),
      ),
      data: (List<UserLibraryItem> items) {
        if (items.isEmpty) {
          return const EmptyState(
            icon: Icons.bookmark_border,
            title: 'No books here',
            message: 'Add books from the book detail page',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          itemCount: items.length,
          itemBuilder: (BuildContext context, int index) {
            final UserLibraryItem item = items[index];
            return _LibraryBookTile(
              item: item,
              onTap: () => context.push(AppRoutes.bookDetail(item.bookId)),
            );
          },
        );
      },
    );
  }
}

class _LibraryBookTile extends StatelessWidget {
  const _LibraryBookTile({required this.item, this.onTap});

  final UserLibraryItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: AppColors.hairline, width: 1),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 60,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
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
                              size: 20,
                            ),
                          );
                        },
                      ),
                    )
                  : const Center(
                      child: Icon(
                        Icons.book,
                        color: AppColors.muted,
                        size: 20,
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    item.title ?? 'Book ${item.bookId}',
                    style: AppTypography.titleSm,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (item.author != null) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(
                      item.author!,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.muted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
