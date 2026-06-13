import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:e_book_library/core/router/app_routes.dart';
import 'package:e_book_library/core/theme/app_colors.dart';

import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/books/domain/entities/book.dart';
import 'package:e_book_library/features/books/presentation/providers/books_providers.dart';
import 'package:e_book_library/features/library/presentation/providers/library_providers.dart';
import 'package:e_book_library/shared/presentation/widgets/app_button.dart';
import 'package:e_book_library/shared/presentation/widgets/book_carousel.dart';
import 'package:e_book_library/shared/presentation/widgets/empty_state.dart';
import 'package:e_book_library/shared/presentation/widgets/rating_stars.dart';
import 'package:e_book_library/shared/presentation/widgets/section_header.dart';
import 'package:e_book_library/shared/presentation/widgets/shimmer_loading.dart';

class BookDetailScreen extends ConsumerWidget {
  const BookDetailScreen({super.key, required this.bookId});

  final String bookId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookAsync = ref.watch(bookDetailProvider(bookId));

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.ink),
          onPressed: () => context.pop(),
        ),
      ),
      body: bookAsync.when(
        loading: () => const _ShimmerBody(),
        error: (Object error, StackTrace stackTrace) => ErrorStateView(
          title: 'Failed to load book',
          message: error.toString(),
          onRetry: () => ref.invalidate(bookDetailProvider(bookId)),
        ),
        data: (Book book) => _BookDetailContent(book: book),
      ),
    );
  }
}

class _BookDetailContent extends ConsumerWidget {
  const _BookDetailContent({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _CoverHero(coverUrl: book.coverUrl),
          _BookInfo(book: book),
          _ActionButtons(book: book),
          if (book.description != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            _Description(description: book.description!),
          ],
          if (book.summary != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            _Summary(
              summary: book.summary!,
              keyPoints: book.keyPoints,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          _ReviewsPreview(bookId: book.id),
          const SizedBox(height: AppSpacing.md),
          _SimilarBooksSection(bookId: book.id),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}

class _CoverHero extends StatelessWidget {
  const _CoverHero({required this.coverUrl});

  final String? coverUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 300,
      color: AppColors.surfaceCard,
      child: coverUrl != null
          ? Image.network(
              coverUrl!,
              fit: BoxFit.cover,
              errorBuilder: (
                BuildContext context,
                Object error,
                StackTrace? stackTrace,
              ) {
                return _coverFallback();
              },
            )
          : _coverFallback(),
    );
  }

  Widget _coverFallback() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            AppColors.surfaceCreamStrong,
            AppColors.surfaceCard,
          ],
        ),
      ),
      child: const Center(
        child: Icon(
          Icons.book,
          color: AppColors.muted,
          size: 64,
        ),
      ),
    );
  }
}

class _BookInfo extends StatelessWidget {
  const _BookInfo({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Column(
        children: <Widget>[
          const SizedBox(height: AppSpacing.md),
          Text(
            book.title,
            style: AppTypography.displaySm,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            book.author,
            style: AppTypography.titleMd.copyWith(color: AppColors.muted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              RatingStars(rating: book.rating),
              const SizedBox(width: AppSpacing.xs),
              Text(
                '${book.ratingCount} reviews',
                style: AppTypography.bodySm.copyWith(color: AppColors.muted),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (book.formats.isNotEmpty)
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              alignment: WrapAlignment.center,
              children: book.formats
                  .map(
                    (String format) => BadgePill(
                      label: format.toUpperCase(),
                    ),
                  )
                  .toList(),
            ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: book.isAvailable
                      ? AppColors.success
                      : AppColors.warning,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                book.status,
                style: AppTypography.bodySm.copyWith(
                  color: AppColors.muted,
                ),
              ),
              if (book.totalCopies > 0) ...<Widget>[
                const SizedBox(width: AppSpacing.xs),
                Text(
                  '${book.availableCopies}/${book.totalCopies} available',
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.muted,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  const _ActionButtons({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        alignment: WrapAlignment.center,
        children: <Widget>[
          if (book.hasPdf)
            AppButton(
              label: 'Read',
              variant: AppButtonVariant.primary,
              icon: Icons.menu_book,
              onPressed: () =>
                  context.push(AppRoutes.pdfReader(book.id)),
            ),
          if (book.hasAudio)
            AppButton(
              label: 'Listen',
              variant: AppButtonVariant.secondary,
              icon: Icons.headphones,
              onPressed: () =>
                  context.push(AppRoutes.audioPlayer(book.id)),
            ),
          AppButton(
            label: 'Borrow',
            variant: AppButtonVariant.secondary,
            icon: Icons.collections_bookmark_outlined,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Coming soon'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
          AppButton(
            label: 'Add to Library',
            variant: AppButtonVariant.secondary,
            icon: Icons.bookmark_add_outlined,
            onPressed: () => _showAddToLibrarySheet(context, book.id),
          ),
        ],
      ),
    );
  }
}

void _showAddToLibrarySheet(BuildContext context, String bookId) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.canvas,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (BuildContext context) => _AddToLibrarySheet(bookId: bookId),
  );
}

class _AddToLibrarySheet extends ConsumerStatefulWidget {
  const _AddToLibrarySheet({required this.bookId});

  final String bookId;

  @override
  ConsumerState<_AddToLibrarySheet> createState() => _AddToLibrarySheetState();
}

class _AddToLibrarySheetState extends ConsumerState<_AddToLibrarySheet> {
  final Set<String> _selected = <String>{};
  bool _submitting = false;

  void _toggle(String shelfType) {
    if (_submitting) return;
    setState(() {
      if (_selected.contains(shelfType)) {
        _selected.remove(shelfType);
      } else {
        _selected.add(shelfType);
      }
    });
  }

  Future<void> _confirm() async {
    if (_selected.isEmpty || _submitting) return;
    setState(() => _submitting = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final addToLibrary = ref.read(addToLibraryProvider);
    final List<String> failed = <String>[];
    for (final String shelfType in _selected) {
      try {
        await addToLibrary(
          bookId: widget.bookId,
          shelfType: shelfType,
        );
      } on Object {
        failed.add(shelfType);
      }
    }
    if (!mounted) return;
    setState(() => _submitting = false);
    navigator.pop();
    final String msg = failed.isEmpty
        ? 'Added to ${_selected.length} shelf${_selected.length == 1 ? '' : 's'}'
        : 'Failed to add to ${failed.length} shelf${failed.length == 1 ? '' : 's'}';
    messenger.showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shelves = <_ShelfOption>[
      const _ShelfOption(
        name: 'Reading',
        shelfType: 'reading',
        icon: Icons.menu_book,
      ),
      const _ShelfOption(
        name: 'Finished',
        shelfType: 'finished',
        icon: Icons.check_circle_outline,
      ),
      const _ShelfOption(
        name: 'Want to Read',
        shelfType: 'want_to_read',
        icon: Icons.bookmark_border,
      ),
      const _ShelfOption(
        name: 'Favorites',
        shelfType: 'favorites',
        icon: Icons.favorite_border,
      ),
    ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.hairline,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const Text('Add to Library', style: AppTypography.titleMd),
            const SizedBox(height: AppSpacing.md),
            ...shelves.map(
              (shelf) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: _submitting ? null : () => _toggle(shelf.shelfType),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _selected.contains(shelf.shelfType)
                            ? AppColors.primary
                            : AppColors.hairline,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      color: _selected.contains(shelf.shelfType)
                          ? AppColors.primary.withValues(alpha: 0.05)
                          : null,
                    ),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: <Widget>[
                        Icon(shelf.icon, color: AppColors.ink),
                        const SizedBox(width: AppSpacing.md),
                        Text(shelf.name, style: AppTypography.bodyMd),
                        const Spacer(),
                        Icon(
                          _selected.contains(shelf.shelfType)
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color: _selected.contains(shelf.shelfType)
                              ? AppColors.primary
                              : AppColors.muted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: _submitting
                  ? 'Adding...'
                  : _selected.isEmpty
                      ? 'Select a shelf'
                      : 'Add to ${_selected.length} shelf${_selected.length == 1 ? '' : 's'}',
              variant: AppButtonVariant.primary,
              expand: true,
              onPressed: (_selected.isEmpty || _submitting)
                  ? null
                  : () => _confirm(),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShelfOption {
  const _ShelfOption({
    required this.name,
    required this.shelfType,
    required this.icon,
  });

  final String name;
  final String shelfType;
  final IconData icon;
}

class _Description extends StatelessWidget {
  const _Description({required this.description});

  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionHeader(title: 'About'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(
            description,
            style: AppTypography.bodyMd,
          ),
        ),
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.summary,
    required this.keyPoints,
  });

  final String summary;
  final List<String> keyPoints;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionHeader(title: 'Summary'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(summary, style: AppTypography.bodySm),
              if (keyPoints.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                ...keyPoints.map(
                  (String point) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Container(
                            width: 4,
                            height: 4,
                            decoration: const BoxDecoration(
                              color: AppColors.muted,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            point,
                            style: AppTypography.bodySm.copyWith(
                              color: AppColors.body,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ReviewsPreview extends ConsumerWidget {
  const _ReviewsPreview({required this.bookId});

  final String bookId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewsAsync = ref.watch(bookReviewsProvider(bookId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SectionHeader(
          title: 'Reviews',
          action: GestureDetector(
            onTap: () => context.push(AppRoutes.bookReviews(bookId)),
            child: Text(
              'See All',
              style: AppTypography.bodySm.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        reviewsAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: ShimmerLoading(height: 80),
          ),
          error: (Object _, StackTrace _) => const SizedBox.shrink(),
          data: (paged) {
            if (paged.items.isEmpty) {
              return Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Text(
                  'No reviews yet',
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.muted,
                  ),
                ),
              );
            }

            final preview = paged.items.take(2).toList();
            return Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Column(
                children: preview
                    .map(
                      (review) => Padding(
                        padding:
                            const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: AppColors.surfaceCard,
                              backgroundImage: review.userAvatarUrl != null
                                  ? NetworkImage(review.userAvatarUrl!)
                                  : null,
                              child: review.userAvatarUrl == null
                                  ? Text(
                                      review.userName.isNotEmpty
                                          ? review.userName[0].toUpperCase()
                                          : '?',
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.muted,
                                      ),
                                    )
                                  : null,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: <Widget>[
                                  Row(
                                    children: <Widget>[
                                      Text(
                                        review.userName,
                                        style: AppTypography.titleSm,
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      RatingStars(
                                        rating:
                                            review.rating.toDouble(),
                                        size: 12,
                                      ),
                                    ],
                                  ),
                                  if (review.content != null) ...<Widget>[
                                    const SizedBox(height: AppSpacing.xxs),
                                    Text(
                                      review.content!,
                                      style: AppTypography.bodySm,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _SimilarBooksSection extends ConsumerWidget {
  const _SimilarBooksSection({required this.bookId});

  final String bookId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final similarAsync = ref.watch(similarBooksProvider(bookId));

    return similarAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: ShimmerLoading(height: 280),
      ),
      error: (Object _, StackTrace _) => const SizedBox.shrink(),
      data: (books) {
        if (books.isEmpty) return const SizedBox.shrink();
        return BookCarousel(
          title: 'Similar Books',
          books: books,
          onBookTap: (book) => context.push(AppRoutes.bookDetail(book.id)),
        );
      },
    );
  }
}

class _ShimmerBody extends StatelessWidget {
  const _ShimmerBody();

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ShimmerLoading(height: 300),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.md,
            ),
            child: Column(
              children: <Widget>[
                ShimmerLoading(height: 24, width: 200),
                SizedBox(height: AppSpacing.sm),
                ShimmerLoading(height: 16, width: 140),
                SizedBox(height: AppSpacing.sm),
                ShimmerLoading(height: 16, width: 180),
                SizedBox(height: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    ShimmerLoading(height: 40, width: 120),
                    SizedBox(width: AppSpacing.sm),
                    ShimmerLoading(height: 40, width: 120),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
