import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:e_book_library/core/router/app_routes.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/books/domain/entities/book_list_item.dart';
import 'package:e_book_library/features/books/presentation/providers/books_providers.dart';
import 'package:e_book_library/shared/presentation/widgets/book_card.dart';
import 'package:e_book_library/shared/presentation/widgets/empty_state.dart';
import 'package:e_book_library/shared/presentation/widgets/shimmer_loading.dart';

class SeeAllScreen extends ConsumerWidget {
  const SeeAllScreen({super.key, required this.section});

  final String section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String title =
        section[0].toUpperCase() + section.substring(1);

    final AsyncValue<List<BookListItem>> books = switch (section) {
      'featured' => ref.watch(featuredBooksProvider),
      'trending' => ref.watch(trendingBooksProvider),
      _ => ref.watch(booksListProvider(const BooksFilter())),
    };

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.ink),
          onPressed: () => context.pop(),
        ),
        title: Text(title, style: AppTypography.titleMd),
      ),
      body: books.when(
        loading: () => GridView.builder(
          padding: const EdgeInsets.all(AppSpacing.md),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisExtent: 300,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: 6,
          itemBuilder: (BuildContext context, int index) {
            return const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ShimmerLoading(height: 200),
                SizedBox(height: 8),
                ShimmerLoading(height: 14),
                SizedBox(height: 4),
                ShimmerLoading(width: 120, height: 12),
              ],
            );
          },
        ),
        error: (Object error, StackTrace stackTrace) => ErrorStateView(
          title: 'Failed to load books',
          message: error.toString(),
          onRetry: () {
            switch (section) {
              case 'featured':
                ref.invalidate(featuredBooksProvider);
              case 'trending':
                ref.invalidate(trendingBooksProvider);
              default:
                ref.invalidate(booksListProvider(const BooksFilter()));
            }
          },
        ),
        data: (List<BookListItem> items) {
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.book_outlined,
              title: 'No books found',
              message: 'Check back later for new additions.',
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(AppSpacing.md),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: 300,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: items.length,
            itemBuilder: (BuildContext context, int index) {
              final BookListItem book = items[index];
              return BookCard(
                book: book,
                onTap: () =>
                    context.push(AppRoutes.bookDetail(book.id)),
              );
            },
          );
        },
      ),
    );
  }
}
