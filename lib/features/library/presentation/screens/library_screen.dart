import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/core/animations/animation_constants.dart';
import 'package:e_book_library/shared/domain/entities/entities.dart';
import 'package:e_book_library/shared/data/models/mock_data.dart';
import 'package:e_book_library/shared/presentation/widgets/widgets.dart';

/// My Library screen with tabs
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isGridView = true;
  String _selectedFilter = 'All';

  final List<String> _filters = ['All', 'Reading', 'Borrowed', 'Reserved'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TransparentStatusBarScaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          // App Bar
          SliverAppBar(
            floating: true,
            pinned: true,
            backgroundColor: theme.scaffoldBackgroundColor,
            elevation: 0,
            title: Text(
              'My Library',
              style: AppTypography.titleLarge.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            actions: [
              // View toggle
              _ViewToggle(
                isGridView: _isGridView,
                onChanged: (value) => setState(() => _isGridView = value),
              ),
              AppIconButton(
                icon: PhosphorIcons.funnelSimple(PhosphorIconsStyle.regular),
                onPressed: () => _showFilterSheet(context),
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(108),
              child: Column(
                children: [
                  // Tab bar
                  TabBar(
                    controller: _tabController,
                    labelStyle: AppTypography.labelLarge.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    unselectedLabelStyle: AppTypography.labelLarge,
                    labelColor: theme.colorScheme.primary,
                    unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
                    indicatorSize: TabBarIndicatorSize.label,
                    dividerColor: Colors.transparent,
                    tabs: const [
                      Tab(text: 'All'),
                      Tab(text: 'Downloads'),
                      Tab(text: 'History'),
                    ],
                  ),

                  // Filter chips
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.sm,
                    ),
                    child: SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _filters.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: AppSpacing.sm),
                        itemBuilder: (context, index) {
                          final filter = _filters[index];
                          final isSelected = filter == _selectedFilter;
                          return AppChip(
                            label: filter,
                            isSelected: isSelected,
                            onTap: () =>
                                setState(() => _selectedFilter = filter),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _AllBooksTab(isGridView: _isGridView, filter: _selectedFilter),
            const _DownloadsTab(),
            const _HistoryTab(),
          ],
        ),
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _FilterSheet(),
    );
  }
}

class _ViewToggle extends StatelessWidget {
  final bool isGridView;
  final ValueChanged<bool> onChanged;

  const _ViewToggle({required this.isGridView, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ToggleButton(
            icon: PhosphorIcons.squaresFour(PhosphorIconsStyle.fill),
            isSelected: isGridView,
            onTap: () => onChanged(true),
          ),
          _ToggleButton(
            icon: PhosphorIcons.list(PhosphorIconsStyle.fill),
            isSelected: !isGridView,
            onTap: () => onChanged(false),
          ),
        ],
      ),
    );
  }
}

class _ToggleButton extends StatelessWidget {
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ToggleButton({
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
        duration: AppAnimations.durationFast,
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

class _AllBooksTab extends StatelessWidget {
  final bool isGridView;
  final String filter;

  const _AllBooksTab({required this.isGridView, required this.filter});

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
          // BookCard at ~165px wide: cover (AspectRatio 0.67 → ~246px)
          // + text rows ≈ 73px total ≈ 319px. Ratio = 165/319 ≈ 0.517.
          // Use 0.50 to give sufficient clearance without clipping.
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
                  onTap: () => context.push('/books/${books[index].id}'),
                )
                .animate(delay: Duration(milliseconds: index * 50))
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
                onTap: () => context.push('/books/${books[index].id}'),
              )
              .animate(delay: Duration(milliseconds: index * 50))
              .fadeIn()
              .slideX(begin: 0.1, end: 0),
    );
  }

  List<Book> _getFilteredBooks() {
    final allBooks = [...MockData.continueReading, ...MockData.featuredBooks];

    if (filter == 'All') return allBooks;
    if (filter == 'Reading') {
      return allBooks.where((b) => b.status == BookStatus.reading).toList();
    }
    if (filter == 'Borrowed') {
      return allBooks.where((b) => b.status == BookStatus.borrowed).toList();
    }
    if (filter == 'Reserved') {
      return allBooks.where((b) => b.status == BookStatus.reserved).toList();
    }
    return allBooks;
  }
}

class _DownloadsTab extends StatelessWidget {
  const _DownloadsTab();

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: PhosphorIcons.downloadSimple(PhosphorIconsStyle.light),
      title: 'No downloads yet',
      description: 'Download books for offline reading',
      actionLabel: 'Browse Books',
      onAction: () {},
    );
  }
}

class _HistoryTab extends StatelessWidget {
  const _HistoryTab();

  @override
  Widget build(BuildContext context) {
    final books = MockData.featuredBooks.take(5).toList();

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: books.length,
      itemBuilder: (context, index) {
        final book = books[index];
        return _HistoryItem(
              book: book,
              date: DateTime.now().subtract(Duration(days: index * 7 + 1)),
              action: index % 2 == 0 ? 'Returned' : 'Finished',
              onTap: () => context.push('/books/${book.id}'),
            )
            .animate(delay: Duration(milliseconds: index * 50))
            .fadeIn()
            .slideY(begin: 0.1, end: 0);
      },
    );
  }
}

class _HistoryItem extends StatelessWidget {
  final Book book;
  final DateTime date;
  final String action;
  final VoidCallback? onTap;

  const _HistoryItem({
    required this.book,
    required this.date,
    required this.action,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Row(
          children: [
            // Book cover
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: Image.network(
                book.coverUrl,
                width: 50,
                height: 75,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: 50,
                  height: 75,
                  color: theme.colorScheme.surfaceContainerHighest,
                  child: Icon(
                    PhosphorIcons.book(PhosphorIconsStyle.light),
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),

            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    style: AppTypography.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    book.author,
                    style: AppTypography.bodySmall.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: action == 'Finished'
                              ? AppColors.success.withValues(alpha: 0.1)
                              : theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(AppRadius.xs),
                        ),
                        child: Text(
                          action,
                          style: AppTypography.caption.copyWith(
                            color: action == 'Finished'
                                ? AppColors.success
                                : theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        _formatDate(date),
                        style: AppTypography.caption.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    if (diff.inDays < 30) return '${diff.inDays ~/ 7} weeks ago';
    return '${date.month}/${date.day}/${date.year}';
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet();

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  String _sortBy = 'Recent';
  final Set<String> _formats = {};
  final Set<String> _categories = {};

  final _sortOptions = ['Recent', 'Title A-Z', 'Author A-Z', 'Progress'];
  final _formatOptions = ['Physical', 'PDF', 'Audiobook'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        bottomPadding + AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filter & Sort',
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextButton(
                onPressed: () => setState(() {
                  _formats.clear();
                  _categories.clear();
                  _sortBy = 'Recent';
                }),
                child: const Text('Reset'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          // Sort by
          Text(
            'Sort by',
            style: AppTypography.labelLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: _sortOptions.map((option) {
              final isSelected = _sortBy == option;
              return AppChip(
                label: option,
                isSelected: isSelected,
                onTap: () => setState(() => _sortBy = option),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Format
          Text(
            'Format',
            style: AppTypography.labelLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            children: _formatOptions.map((option) {
              final isSelected = _formats.contains(option);
              return AppChip(
                label: option,
                isSelected: isSelected,
                onTap: () => setState(() {
                  if (isSelected) {
                    _formats.remove(option);
                  } else {
                    _formats.add(option);
                  }
                }),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Apply button
          AppButton(
            text: 'Apply Filters',
            onPressed: () => Navigator.pop(context),
            isFullWidth: true,
          ),
        ],
      ),
    );
  }
}
