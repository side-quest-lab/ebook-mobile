import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:e_book_library/core/network/pagination.dart';
import 'package:e_book_library/features/books/data/books_repository_impl.dart';
import 'package:e_book_library/features/books/domain/books_repository.dart';
import 'package:e_book_library/features/books/domain/entities/banner.dart';
import 'package:e_book_library/features/books/domain/entities/book.dart';
import 'package:e_book_library/features/books/domain/entities/book_list_item.dart';
import 'package:e_book_library/features/books/domain/entities/category.dart';
import 'package:e_book_library/features/books/domain/entities/review.dart';
import 'package:e_book_library/features/books/domain/entities/search_suggestion.dart';
import 'package:e_book_library/shared/data/api/api_providers.dart';

class BooksFilter {
  const BooksFilter({this.category, this.format, this.status, this.sort});

  final String? category;
  final String? format;
  final String? status;
  final String? sort;
}

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void update(String query) {
    state = query;
  }
}

final Provider<BooksRepository> booksRepositoryProvider =
    Provider<BooksRepository>((Ref ref) {
  return BooksRepositoryImpl(dioClient: ref.watch(dioClientProvider));
});

final FutureProvider<List<Category>> categoriesProvider =
    FutureProvider<List<Category>>((Ref ref) async {
  final Paged<Category> paged =
      await ref.watch(booksRepositoryProvider).categories();
  return paged.items;
});

final FutureProvider<List<Banner>> bannersProvider =
    FutureProvider<List<Banner>>((Ref ref) {
  return ref.watch(booksRepositoryProvider).banners();
});

final FutureProvider<List<BookListItem>> featuredBooksProvider =
    FutureProvider<List<BookListItem>>((Ref ref) async {
  final Paged<BookListItem> paged =
      await ref.watch(booksRepositoryProvider).featured();
  return paged.items;
});

final FutureProvider<List<BookListItem>> trendingBooksProvider =
    FutureProvider<List<BookListItem>>((Ref ref) async {
  final Paged<BookListItem> paged =
      await ref.watch(booksRepositoryProvider).trending();
  return paged.items;
});

const int _pagedPageSize = 20;

class FeaturedBooksNotifier extends AsyncNotifier<Paged<BookListItem>> {
  @override
  Future<Paged<BookListItem>> build() {
    return ref
        .watch(booksRepositoryProvider)
        .featured(offset: 0, limit: _pagedPageSize);
  }

  Future<void> loadMore() async {
    final Paged<BookListItem>? current = state.value;
    if (current == null || !current.hasMore) return;
    final Paged<BookListItem> next = await ref
        .read(booksRepositoryProvider)
        .featured(offset: current.offset + current.limit, limit: _pagedPageSize);
    state = AsyncValue<Paged<BookListItem>>.data(
      current.copyWithAppending(next.items),
    );
  }
}

class TrendingBooksNotifier extends AsyncNotifier<Paged<BookListItem>> {
  @override
  Future<Paged<BookListItem>> build() {
    return ref
        .watch(booksRepositoryProvider)
        .trending(offset: 0, limit: _pagedPageSize);
  }

  Future<void> loadMore() async {
    final Paged<BookListItem>? current = state.value;
    if (current == null || !current.hasMore) return;
    final Paged<BookListItem> next = await ref
        .read(booksRepositoryProvider)
        .trending(offset: current.offset + current.limit, limit: _pagedPageSize);
    state = AsyncValue<Paged<BookListItem>>.data(
      current.copyWithAppending(next.items),
    );
  }
}

final AsyncNotifierProvider<FeaturedBooksNotifier, Paged<BookListItem>>
    featuredPagedBooksProvider =
    AsyncNotifierProvider<FeaturedBooksNotifier, Paged<BookListItem>>(
  FeaturedBooksNotifier.new,
);

final AsyncNotifierProvider<TrendingBooksNotifier, Paged<BookListItem>>
    trendingPagedBooksProvider =
    AsyncNotifierProvider<TrendingBooksNotifier, Paged<BookListItem>>(
  TrendingBooksNotifier.new,
);

final searchSuggestionsProvider =
    FutureProvider.family<List<SearchSuggestion>, String>(
  (Ref ref, String query) async {
    if (query.trim().length < 2) {
      return const <SearchSuggestion>[];
    }
    final BooksRepository repo = ref.watch(booksRepositoryProvider);
    return repo.searchSuggestions(query);
  },
);

final bookDetailProvider = FutureProvider.family<Book, String>(
    (Ref ref, String bookId) {
  return ref.watch(booksRepositoryProvider).detail(bookId);
});

final similarBooksProvider = FutureProvider.family<List<BookListItem>, String>(
    (Ref ref, String bookId) {
  return ref.watch(booksRepositoryProvider).similar(bookId);
});

final bookReviewsProvider = FutureProvider.family<Paged<Review>, String>(
    (Ref ref, String bookId) {
  return ref.watch(booksRepositoryProvider).reviews(bookId);
});

final searchQueryProvider =
    NotifierProvider<SearchQueryNotifier, String>(SearchQueryNotifier.new);

final FutureProvider<Paged<BookListItem>> searchResultsProvider =
    FutureProvider<Paged<BookListItem>>((Ref ref) async {
  final String query = ref.watch(searchQueryProvider);
  if (query.isEmpty) {
    return const Paged<BookListItem>(
      items: <BookListItem>[],
      total: 0,
      limit: 20,
      offset: 0,
    );
  }
  await Future<void>.delayed(const Duration(milliseconds: 300));
  return ref.watch(booksRepositoryProvider).search(q: query);
});

final booksListProvider =
    FutureProvider.family<List<BookListItem>, BooksFilter>(
        (Ref ref, BooksFilter filter) {
  return ref.watch(booksRepositoryProvider).list(
        category: filter.category,
        format: filter.format,
        status: filter.status,
        sort: filter.sort,
      );
});
