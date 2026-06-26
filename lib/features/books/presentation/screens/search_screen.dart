import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:e_book_library/core/router/app_routes.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/core/network/pagination.dart';
import 'package:e_book_library/features/books/domain/entities/book_list_item.dart';
import 'package:e_book_library/features/books/domain/entities/search_suggestion.dart';
import 'package:e_book_library/features/books/presentation/providers/books_providers.dart';
import 'package:e_book_library/shared/presentation/widgets/book_tile.dart';
import 'package:e_book_library/shared/presentation/widgets/empty_state.dart';
import 'package:e_book_library/shared/presentation/widgets/shimmer_loading.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _debounce;
  Timer? _suggestionsDebounce;
  String _suggestionsQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _suggestionsDebounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    final String text = _searchController.text;
    _onSearchChanged(text);
    _onSuggestionsChanged(text);
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      ref.read(searchQueryProvider.notifier).update(query);
    });
  }

  void _onSuggestionsChanged(String query) {
    _suggestionsDebounce?.cancel();
    _suggestionsDebounce = Timer(const Duration(milliseconds: 200), () {
      if (!mounted) return;
      setState(() => _suggestionsQuery = query);
    });
  }

  @override
  Widget build(BuildContext context) {
    final String query = ref.watch(searchQueryProvider);
    final AsyncValue<Paged<BookListItem>> results =
        ref.watch(searchResultsProvider);
    final AsyncValue<List<SearchSuggestion>> suggestions =
        ref.watch(searchSuggestionsProvider(_suggestionsQuery));

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.ink),
          onPressed: () => context.pop(),
        ),
        titleSpacing: 0,
        title: TextField(
          controller: _searchController,
          autofocus: true,
          style: AppTypography.bodyMd,
          decoration: InputDecoration(
            hintText: 'Search books, authors...',
            hintStyle: AppTypography.bodyMd.copyWith(
              color: AppColors.mutedSoft,
            ),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              vertical: AppSpacing.sm,
            ),
          ),
        ),
      ),
      body: query.isEmpty
          ? const EmptyState(
              icon: Icons.search,
              title: 'Search Books',
              message: 'Type to search by title, author, or ISBN',
            )
          : Column(
              children: <Widget>[
                _SuggestionList(
                  suggestions: suggestions,
                  onTap: (SearchSuggestion s) =>
                      context.push(AppRoutes.bookDetail(s.id)),
                ),
                Expanded(
                  child: results.when(
                    loading: () => ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      itemCount: 6,
                      itemBuilder: (BuildContext context, int index) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.sm,
                          ),
                          child: Row(
                            children: <Widget>[
                              const ShimmerLoading(
                                width: 60,
                                height: 80,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: <Widget>[
                                    const ShimmerLoading(
                                      width: double.infinity,
                                      height: 16,
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    ShimmerLoading(
                                      width:
                                          MediaQuery.of(context).size.width *
                                              0.5,
                                      height: 14,
                                    ),
                                    const SizedBox(height: AppSpacing.xxs),
                                    ShimmerLoading(
                                      width:
                                          MediaQuery.of(context).size.width *
                                              0.3,
                                      height: 12,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    error: (Object error, StackTrace stackTrace) =>
                        ErrorStateView(
                      title: 'Search failed',
                      message: error.toString(),
                      onRetry: () =>
                          ref.invalidate(searchResultsProvider),
                    ),
                    data: (Paged<BookListItem> paged) {
                      if (paged.items.isEmpty) {
                        return const EmptyState(
                          icon: Icons.search_off,
                          title: 'No results',
                          message: 'Try a different search term',
                        );
                      }

return Column(
                      children: <Widget>[
                        if (paged.total > 0)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.xs,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Showing ${paged.items.length} of ${paged.total}',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.muted,
                                ),
                              ),
                            ),
                          ),
                        Expanded(
                          child: ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                            ),
                            itemCount:
                                paged.items.length + (paged.hasMore ? 1 : 0),
                            itemBuilder: (BuildContext context, int index) {
                              if (index >= paged.items.length) {
                                return const Padding(
                                  padding: EdgeInsets.all(AppSpacing.md),
                                  child: Center(
                                    child: SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.muted,
                                      ),
                                    ),
                                  ),
                                );
                              }

                              final BookListItem item = paged.items[index];
                              return BookTile(
                                book: item,
                                onTap: () => context.push(
                                  AppRoutes.bookDetail(item.id),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class _SuggestionList extends StatelessWidget {
  const _SuggestionList({required this.suggestions, required this.onTap});

  final AsyncValue<List<SearchSuggestion>> suggestions;
  final ValueChanged<SearchSuggestion> onTap;

  @override
  Widget build(BuildContext context) {
    return suggestions.when(
      data: (List<SearchSuggestion> items) {
        if (items.isEmpty) return const SizedBox.shrink();
        final List<SearchSuggestion> top = items.take(5).toList();
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.canvas,
            border: Border(
              bottom: BorderSide(
                color: AppColors.hairlineSoft,
                width: 1,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.xs,
                ),
                child: Text(
                  'Suggestions',
                  style: AppTypography.caption,
                ),
              ),
              for (final SearchSuggestion s in top)
                InkWell(
                  onTap: () => onTap(s),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    child: Row(
                      children: <Widget>[
                        const Icon(
                          Icons.search,
                          size: 16,
                          color: AppColors.muted,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            '${s.title} — ${s.author}',
                            style: AppTypography.bodySm,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}
