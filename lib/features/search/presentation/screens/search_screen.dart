import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/core/animations/animation_constants.dart';
import 'package:e_book_library/shared/domain/entities/entities.dart';
import 'package:e_book_library/shared/presentation/widgets/widgets.dart';
import 'package:e_book_library/features/books/presentation/providers/books_providers.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  final List<String> _recentSearches = [
    'Atomic Habits',
    'Science Fiction',
    'Cal Newport',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TransparentStatusBarScaffold(
      extendBodyBehindAppBar: false,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(
                    LucideIcons.arrowLeft,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),

                Expanded(
                  child: AppSearchBar(
                    controller: _searchController,
                    hint: 'Search books, authors, genres...',
                    autofocus: true,
                    onChanged: (value) => setState(() => _query = value),
                    onClear: () => setState(() {
                      _query = '';
                      _searchController.clear();
                    }),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: AnimatedSwitcher(
        duration: AppAnimations.durationNormal,
        child: _query.isEmpty ? _buildSuggestions(theme) : _buildResults(),
      ),
    );
  }

  Widget _buildSuggestions(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_recentSearches.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Searches',
                  style: AppTypography.titleSmall.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => _recentSearches.clear()),
                  child: const Text('Clear'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: _recentSearches.map((search) {
                return _SearchChip(
                  label: search,
                  onTap: () {
                    _searchController.text = search;
                    setState(() => _query = search);
                  },
                  onDelete: () =>
                      setState(() => _recentSearches.remove(search)),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],

          Text(
            'Popular Searches',
            style: AppTypography.titleSmall.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ...[
            'Fiction',
            'Self-Improvement',
            'Technology',
            'Biography',
            'History',
          ].asMap().entries.map(
            (entry) => _PopularSearchItem(
              term: entry.value,
              index: entry.key + 1,
              onTap: () {
                _searchController.text = entry.value;
                setState(() => _query = entry.value);
              },
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          _CategorySuggestions(),
        ],
      ),
    ).animate().fadeIn();
  }

  Widget _buildResults() {
    if (_query.isEmpty) {
      return const EmptyState(
        icon: LucideIcons.search,
        title: 'No results found',
        description: 'Try searching for a different term',
      );
    }

    final searchAsync = ref.watch(searchBooksProvider(_query));

    return searchAsync.when(
      data: (results) {
        if (results.isEmpty) {
          return const EmptyState(
            icon: LucideIcons.search,
            title: 'No results found',
            description: 'Try searching for a different term',
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text(
                '${results.length} results for "$_query"',
                style: AppTypography.bodySmall.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                itemCount: results.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (context, index) {
                  final book = results[index];
                  return BookListTile(
                        book: book,
                        onTap: () => context.push('/books/${book.id}'),
                      )
                      .animate(delay: Duration(milliseconds: index * 50))
                      .fadeIn()
                      .slideX(begin: 0.1, end: 0);
                },
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, __) => EmptyState(
        icon: LucideIcons.search,
        title: 'Search failed',
        description: err.toString(),
      ),
    );
  }
}

class _CategorySuggestions extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return categoriesAsync.when(
      data: (categories) {
        if (categories.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Browse by Category',
              style: AppTypography.titleSmall.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: AppSpacing.md,
              mainAxisSpacing: AppSpacing.md,
              childAspectRatio: 2.2,
              children: categories.take(6).map((cat) {
                return _CategoryCard(category: cat);
              }).toList(),
            ),
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _SearchChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _SearchChip({
    required this.label,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              LucideIcons.history,
              size: 16,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            GestureDetector(
              onTap: onDelete,
              child: Icon(
                LucideIcons.x,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PopularSearchItem extends StatelessWidget {
  final String term;
  final int index;
  final VoidCallback onTap;

  const _PopularSearchItem({
    required this.term,
    required this.index,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: index <= 3
                      ? AppColors.accent.withValues(alpha: 0.2)
                      : theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                ),
                child: Center(
                  child: Text(
                    '$index',
                    style: AppTypography.labelMedium.copyWith(
                      color: index <= 3
                          ? AppColors.accent
                          : theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text(term, style: AppTypography.bodyMedium)),
              const Icon(
                LucideIcons.trendingUp,
                size: 18,
                color: AppColors.success,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final Category category;

  const _CategoryCard({required this.category});

  static IconData _iconForCategory(String name) {
    switch (name.toLowerCase()) {
      case 'fiction':
        return LucideIcons.book;
      case 'non-fiction':
        return LucideIcons.bookOpen;
      case 'science':
        return LucideIcons.flaskConical;
      case 'technology':
        return LucideIcons.monitor;
      case 'business':
        return LucideIcons.briefcase;
      case 'self-help':
        return LucideIcons.sprout;
      case 'history':
        return LucideIcons.building2;
      case 'biography':
        return LucideIcons.user;
      case 'fantasy':
        return LucideIcons.sparkles;
      case 'mystery':
        return LucideIcons.search;
      default:
        return LucideIcons.bookOpen;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Icon(
                _iconForCategory(category.name),
                size: 24,
                color: AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      category.name,
                      style: AppTypography.labelMedium.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${category.bookCount} books',
                      style: AppTypography.caption.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
