import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_radii.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/books/domain/entities/review.dart';
import 'package:e_book_library/features/books/presentation/providers/books_providers.dart';
import 'package:e_book_library/shared/presentation/widgets/app_button.dart';
import 'package:e_book_library/shared/presentation/widgets/app_text_field.dart';
import 'package:e_book_library/shared/presentation/widgets/empty_state.dart';
import 'package:e_book_library/shared/presentation/widgets/rating_stars.dart';
import 'package:e_book_library/shared/presentation/widgets/shimmer_loading.dart';

class BookReviewsScreen extends ConsumerWidget {
  const BookReviewsScreen({super.key, required this.bookId});

  final String bookId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<dynamic> reviews = ref.watch(bookReviewsProvider(bookId));

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.ink),
          onPressed: () => context.pop(),
        ),
        title: const Text('Reviews', style: AppTypography.titleMd),
      ),
      body: reviews.when(
        loading: () => ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: 5,
          itemBuilder: (BuildContext context, int index) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const ShimmerLoading(width: 40, height: 40),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        ShimmerLoading(
                          width: MediaQuery.of(context).size.width * 0.4,
                          height: 14,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        ShimmerLoading(
                          width: MediaQuery.of(context).size.width * 0.2,
                          height: 12,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        const ShimmerLoading(
                          width: double.infinity,
                          height: 48,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        error: (Object error, StackTrace stackTrace) => ErrorStateView(
          title: 'Failed to load reviews',
          message: error.toString(),
          onRetry: () => ref.invalidate(bookReviewsProvider(bookId)),
        ),
        data: (dynamic paged) {
          final List<Review> items = (paged.items as List<Review>?) ?? <Review>[];

          if (items.isEmpty) {
            return Column(
              children: <Widget>[
                const Expanded(
                  child: EmptyState(
                    icon: Icons.rate_review_outlined,
                    title: 'No reviews yet',
                    message: 'Be the first to share your thoughts.',
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: AppButton(
                    label: 'Write a Review',
                    expand: true,
                    onPressed: () => _showWriteReviewSheet(context, bookId),
                  ),
                ),
              ],
            );
          }

          return Column(
            children: <Widget>[
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: items.length,
                  separatorBuilder: (BuildContext context, int index) {
                    return const Divider(
                      color: AppColors.hairline,
                      height: AppSpacing.lg,
                    );
                  },
                  itemBuilder: (BuildContext context, int index) {
                    final Review review = items[index];
                    return _ReviewCard(review: review);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: AppButton(
                  label: 'Write a Review',
                  expand: true,
                  onPressed: () => _showWriteReviewSheet(context, bookId),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showWriteReviewSheet(BuildContext context, String bookId) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.canvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.lg),
        ),
      ),
      builder: (BuildContext context) {
        return _WriteReviewSheet(bookId: bookId);
      },
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.surfaceCard,
                child: Text(
                  review.userName.isNotEmpty
                      ? review.userName[0].toUpperCase()
                      : '?',
                  style: AppTypography.bodySm.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      review.userName,
                      style: AppTypography.bodySm.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      review.createdAt,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          RatingStars(rating: review.rating.toDouble(), size: 14),
          if (review.content != null) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              review.content!,
              style: AppTypography.bodySm,
            ),
          ],
        ],
      ),
    );
  }
}

class _WriteReviewSheet extends ConsumerStatefulWidget {
  const _WriteReviewSheet({required this.bookId});

  final String bookId;

  @override
  ConsumerState<_WriteReviewSheet> createState() =>
      _WriteReviewSheetState();
}

class _WriteReviewSheetState extends ConsumerState<_WriteReviewSheet> {
  int _rating = 0;
  final TextEditingController _textController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_rating == 0) return;

    setState(() {
      _submitting = true;
    });

    try {
      await ref.read(booksRepositoryProvider).createReview(
            widget.bookId,
            rating: _rating,
            content: _textController.text.trim().isEmpty
                ? null
                : _textController.text.trim(),
          );
      ref.invalidate(bookReviewsProvider(widget.bookId));
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to submit review: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        top: AppSpacing.md,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.md,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('Write a Review', style: AppTypography.titleMd),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List<Widget>.generate(5, (int index) {
              final int starValue = index + 1;
              return GestureDetector(
                onTap: _submitting
                    ? null
                    : () {
                        setState(() {
                          _rating = starValue;
                        });
                      },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(
                    starValue <= _rating ? Icons.star : Icons.star_border,
                    size: 32,
                    color: AppColors.accentAmber,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: _textController,
            hint: 'Share your thoughts...',
            maxLines: 4,
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Submit',
            expand: true,
            onPressed: _rating == 0 || _submitting ? null : _submit,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }
}
