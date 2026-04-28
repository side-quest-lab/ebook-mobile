import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/shared/domain/entities/entities.dart';
import 'package:e_book_library/shared/presentation/widgets/cards/book_card.dart';
import 'package:e_book_library/shared/presentation/widgets/common/common_widgets.dart';

class BookSection extends StatelessWidget {
  final String title;
  final String? emoji;
  final List<Book> books;
  final bool showProgress;
  final String collectionId;

  const BookSection({
    super.key,
    required this.title,
    this.emoji,
    required this.books,
    this.showProgress = false,
    required this.collectionId,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: SectionHeader(
              title: title,
              emoji: emoji,
              actionLabel: 'See All',
              actionIcon: Icons.arrow_forward_ios_rounded,
              onAction: () {
                final displayTitle = emoji != null ? '$title $emoji' : title;
                context.push(
                  '/see-all/$collectionId?title=${Uri.encodeComponent(displayTitle)}',
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 310,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              itemCount: books.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
              itemBuilder: (context, index) => BookCard(
                book: books[index],
                showProgress: showProgress,
                index: index,
                onTap: () => context.push('/books/${books[index].id}'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
