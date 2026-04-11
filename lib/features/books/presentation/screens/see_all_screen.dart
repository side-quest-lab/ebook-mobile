import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/shared/domain/entities/entities.dart';
import 'package:e_book_library/shared/data/models/mock_data.dart';
import 'package:e_book_library/shared/presentation/widgets/widgets.dart';

/// See all screen for various book collections
class SeeAllScreen extends StatefulWidget {
  final String title;
  final String collectionId;
  final List<Book>? books;

  const SeeAllScreen({
    super.key,
    required this.title,
    required this.collectionId,
    this.books,
  });

  @override
  State<SeeAllScreen> createState() => _SeeAllScreenState();
}

class _SeeAllScreenState extends State<SeeAllScreen> {
  late bool _isGridView;
  late List<Book> _books;

  @override
  void initState() {
    super.initState();
    _isGridView = true;
    _books = widget.books ?? _getBooksByCollection(widget.collectionId);
  }

  List<Book> _getBooksByCollection(String collectionId) {
    // Handle category browsing
    if (collectionId.startsWith('category-')) {
      final categoryId = collectionId.replaceFirst('category-', '');
      final categoryMap = {
        'cat-1': 'Fiction',
        'cat-2': 'Non-Fiction',
        'cat-3': 'Science',
        'cat-4': 'Technology',
        'cat-5': 'Business',
        'cat-6': 'Self-Help',
        'cat-7': 'History',
        'cat-8': 'Biography',
        'cat-9': 'Fantasy',
        'cat-10': 'Mystery',
        'fiction': 'Fiction',
        'non-fiction': 'Non-Fiction',
        'science': 'Science',
        'technology': 'Technology',
        'business': 'Business',
        'self-help': 'Self-Help',
        'history': 'History',
        'biography': 'Biography',
        'fantasy': 'Fantasy',
        'mystery': 'Mystery',
      };
      final categoryName = categoryMap[categoryId];
      if (categoryName != null) {
        return MockData.featuredBooks
            .where((b) => b.categories.contains(categoryName))
            .toList();
      }
    }

    switch (collectionId) {
      case 'continue-reading':
        return MockData.continueReading;
      case 'trending':
        return MockData.trendingBooks;
      case 'staff-picks':
        return MockData.featuredBooks;
      case 'categories':
        return []; // Show categories grid
      default:
        return MockData.featuredBooks;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(
          widget.title,
          style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.w700),
        ),
        actions: widget.collectionId != 'categories'
            ? [
                // View toggle
                Container(
                  margin: const EdgeInsets.only(right: AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _ViewToggleBtn(
                        icon: Icons.grid_view_rounded,
                        isSelected: _isGridView,
                        onTap: () => setState(() => _isGridView = true),
                      ),
                      _ViewToggleBtn(
                        icon: Icons.view_list_rounded,
                        isSelected: !_isGridView,
                        onTap: () => setState(() => _isGridView = false),
                      ),
                    ],
                  ),
                ),
              ]
            : null,
      ),
      body: widget.collectionId == 'categories'
          ? _buildCategoriesGrid(theme)
          : _books.isEmpty
          ? const EmptyState(
              icon: Icons.book_outlined,
              title: 'No books found',
              description: 'Check back later for new additions',
            )
          : _buildBookList(theme),
    );
  }

  Widget _buildCategoriesGrid(ThemeData theme) {
    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.lg),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.2,
        crossAxisSpacing: AppSpacing.md,
        mainAxisSpacing: AppSpacing.md,
      ),
      itemCount: MockData.categories.length,
      itemBuilder: (context, index) {
        final cat = MockData.categories[index];
        return _CategoryCard(
              icon: cat.icon,
              name: cat.name,
              bookCount: cat.bookCount,
              onTap: () => context.push(
                '/see-all/category-${cat.id}?title=${Uri.encodeComponent(cat.name)}',
              ),
            )
            .animate(delay: Duration(milliseconds: index * 50))
            .fadeIn()
            .slideY(begin: 0.1, end: 0);
      },
    );
  }

  Widget _buildBookList(ThemeData theme) {
    if (_isGridView) {
      return GridView.builder(
        padding: const EdgeInsets.all(AppSpacing.lg),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.50,
          crossAxisSpacing: AppSpacing.md,
          mainAxisSpacing: AppSpacing.md,
        ),
        itemCount: _books.length,
        itemBuilder: (context, index) =>
            BookCard(
                  book: _books[index],
                  showProgress: widget.collectionId == 'continue-reading',
                  index: index,
                  onTap: () => context.push('/books/${_books[index].id}'),
                )
                .animate(delay: Duration(milliseconds: index * 30))
                .fadeIn()
                .slideY(begin: 0.1, end: 0),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: _books.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) =>
          BookListTile(
                book: _books[index],
                showProgress: widget.collectionId == 'continue-reading',
                onTap: () => context.push('/books/${_books[index].id}'),
              )
              .animate(delay: Duration(milliseconds: index * 30))
              .fadeIn()
              .slideX(begin: 0.1, end: 0),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final String? icon;
  final String name;
  final int bookCount;
  final VoidCallback onTap;

  const _CategoryCard({
    this.icon,
    required this.name,
    required this.bookCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: theme.colorScheme.outlineVariant, width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null)
              Text(
                icon!,
                style: const TextStyle(fontFamily: '.SF UI Text', fontSize: 40),
              )
            else
              Icon(
                Icons.category_outlined,
                size: 40,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              name,
              style: AppTypography.titleMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              '$bookCount books',
              style: AppTypography.bodySmall.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ViewToggleBtn extends StatelessWidget {
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ViewToggleBtn({
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.xs),
        ),
        child: Icon(
          icon,
          size: 20,
          color: isSelected
              ? theme.colorScheme.onPrimary
              : theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
