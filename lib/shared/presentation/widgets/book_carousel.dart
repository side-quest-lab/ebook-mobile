import 'package:flutter/material.dart';

import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/books/domain/entities/book_list_item.dart';
import 'package:e_book_library/shared/presentation/widgets/book_card.dart';
import 'package:e_book_library/shared/presentation/widgets/section_header.dart';

class BookCarousel extends StatelessWidget {
  const BookCarousel({
    super.key,
    required this.title,
    required this.books,
    this.onSeeAll,
    this.onBookTap,
  });

  final String title;
  final List<BookListItem> books;
  final VoidCallback? onSeeAll;
  final ValueChanged<BookListItem>? onBookTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SectionHeader(
          title: title,
          action: onSeeAll != null
              ? GestureDetector(
                  onTap: onSeeAll,
                  child: Text(
                    'See All',
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                )
              : null,
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 280,
          child: AnimationLimiter(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              itemCount: books.length,
              separatorBuilder: (BuildContext context, int index) {
                return const SizedBox(width: AppSpacing.md);
              },
              itemBuilder: (BuildContext context, int index) {
                return AnimationConfiguration.staggeredList(
                  position: index,
                  duration: const Duration(milliseconds: 375),
                  child: SlideAnimation(
                    horizontalOffset: 50.0,
                    child: FadeInAnimation(
                      child: SizedBox(
                        width: 140,
                        child: BookCard(
                          book: books[index],
                          onTap: onBookTap != null
                              ? () => onBookTap!(books[index])
                              : null,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
