import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/animations/animation_constants.dart';
import '../../../../shared/domain/entities/entities.dart';
import '../../../../shared/data/models/mock_data.dart';
import '../../../../shared/presentation/widgets/widgets.dart';

/// Search screen with animated results
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  List<String> _recentSearches = ['Atomic Habits', 'Science Fiction', 'Cal Newport'];
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Book> get _filteredBooks {
    if (_query.isEmpty) return [];
    final lowerQuery = _query.toLowerCase();
    return [...MockData.featuredBooks, ...MockData.trendingBooks]
        .where((book) =>
            book.title.toLowerCase().contains(lowerQuery) ||
            book.author.toLowerCase().contains(lowerQuery) ||
            book.categories.any((c) => c.toLowerCase().contains(lowerQuery)))
        .toList();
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
                // Back button
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(
                    PhosphorIcons.arrowLeft(PhosphorIconsStyle.regular),
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),

                // Search bar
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
        child: _query.isEmpty ? _buildSuggestions() : _buildResults(),
      ),
    );
  }

  Widget _buildSuggestions() {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Recent searches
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
                  onDelete: () => setState(() => _recentSearches.remove(search)),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],

          // Popular searches
          Text(
            'Popular Searches',
            style: AppTypography.titleSmall.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ...['Fiction', 'Self-Improvement', 'Technology', 'Biography', 'History']
              .asMap()
              .entries
              .map((entry) => _PopularSearchItem(
                    term: entry.value,
                    index: entry.key + 1,
                    onTap: () {
                      _searchController.text = entry.value;
                      setState(() => _query = entry.value);
                    },
                  )),

          const SizedBox(height: AppSpacing.xl),

          // Browse categories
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
            children: MockData.categories.take(6).map((cat) {
              return _CategoryCard(category: cat);
            }).toList(),
          ),
        ],
      ),
    ).animate().fadeIn();
  }

  Widget _buildResults() {
    final results = _filteredBooks;

    if (results.isEmpty) {
      return EmptyState(
        icon: PhosphorIcons.magnifyingGlass(PhosphorIconsStyle.light),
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
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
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
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              PhosphorIcons.clockCounterClockwise(PhosphorIconsStyle.regular),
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
                PhosphorIcons.x(PhosphorIconsStyle.regular),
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
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.sm,
          ),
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
              Expanded(
                child: Text(
                  term,
                  style: AppTypography.bodyMedium,
                ),
              ),
              Icon(
                PhosphorIcons.trendUp(PhosphorIconsStyle.regular),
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
        return PhosphorIcons.book(PhosphorIconsStyle.regular);
      case 'non-fiction':
        return PhosphorIcons.bookOpen(PhosphorIconsStyle.regular);
      case 'science':
        return PhosphorIcons.flask(PhosphorIconsStyle.regular);
      case 'technology':
        return PhosphorIcons.desktop(PhosphorIconsStyle.regular);
      case 'business':
        return PhosphorIcons.briefcase(PhosphorIconsStyle.regular);
      case 'self-help':
        return PhosphorIcons.plant(PhosphorIconsStyle.regular);
      case 'history':
        return PhosphorIcons.buildings(PhosphorIconsStyle.regular);
      case 'biography':
        return PhosphorIcons.user(PhosphorIconsStyle.regular);
      case 'fantasy':
        return PhosphorIcons.sparkle(PhosphorIconsStyle.regular);
      case 'mystery':
        return PhosphorIcons.magnifyingGlass(PhosphorIconsStyle.regular);
      default:
        return PhosphorIcons.books(PhosphorIconsStyle.regular);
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
