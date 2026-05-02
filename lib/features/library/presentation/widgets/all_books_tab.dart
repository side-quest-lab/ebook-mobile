import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:e_book_library/core/animations/animation_constants.dart';
import 'package:e_book_library/core/router/app_router.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/shared/domain/entities/entities.dart';
import 'package:e_book_library/shared/data/models/mock_data.dart';
import 'package:e_book_library/shared/presentation/widgets/widgets.dart';

class AllBooksTab extends StatelessWidget {
  final bool isGridView;
  final String filter;

  const AllBooksTab({
    required this.isGridView,
    required this.filter,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final books = _getFilteredBooks();

    if (books.isEmpty) {
      return EmptyState(
        icon: PhosphorIcons.books(PhosphorIconsStyle.light),
        title: 'No books found',
        description: 'Start exploring our collection and borrow books!',
        actionLabel: 'Browse Books',
        onAction: () {},
      );
    }

    if (isGridView) {
      return GridView.builder(
        padding: const EdgeInsets.all(AppSpacing.lg),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.50,
          crossAxisSpacing: AppSpacing.md,
          mainAxisSpacing: AppSpacing.md,
        ),
        itemCount: books.length,
        itemBuilder: (context, index) =>
            BookCard(
                  book: books[index],
                  showProgress: true,
                  index: index,
                  onTap: () => context.push(
                    AppRoutes.bookDetail.replaceFirst(':id', books[index].id),
                  ),
                )
                .animate(delay: AppAnimations.staggerDelay * index)
                .fadeIn()
                .slideY(begin: 0.1, end: 0),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: books.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) =>
          BookListTile(
                book: books[index],
                showProgress: true,
                onTap: () => context.push(
                  AppRoutes.bookDetail.replaceFirst(':id', books[index].id),
                ),
              )
              .animate(delay: AppAnimations.staggerDelay * index)
              .fadeIn()
              .slideX(begin: 0.1, end: 0),
    );
  }

  List<Book> _getFilteredBooks() {
    final allBooks = [...MockData.continueReading, ...MockData.featuredBooks];

    return switch (filter) {
      'Reading' =>
        allBooks.where((b) => b.status == BookStatus.reading).toList(),
      'Borrowed' =>
        allBooks.where((b) => b.status == BookStatus.borrowed).toList(),
      'Reserved' =>
        allBooks.where((b) => b.status == BookStatus.reserved).toList(),
      _ => allBooks,
    };
  }
}
