import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:e_book_library/features/auth/presentation/providers/auth_providers.dart';
import 'package:e_book_library/features/books/data/books_api_service.dart';
import 'package:e_book_library/features/books/data/repositories/books_repository_impl.dart';
import 'package:e_book_library/features/books/domain/repositories/books_repository.dart';
import 'package:e_book_library/shared/domain/entities/entities.dart';

part 'books_providers.g.dart';

@riverpod
BooksApiService booksApiService(Ref ref) {
  return BooksApiService(dio: ref.watch(dioClientProvider));
}

@riverpod
BooksRepository booksRepository(Ref ref) {
  return BooksRepositoryImpl(
    apiService: ref.watch(booksApiServiceProvider),
  );
}

@riverpod
Future<List<Book>> featuredBooks(Ref ref) async {
  final repo = ref.watch(booksRepositoryProvider);
  return repo.getFeaturedBooks();
}

@riverpod
Future<List<Book>> trendingBooks(Ref ref) async {
  final repo = ref.watch(booksRepositoryProvider);
  return repo.getTrendingBooks();
}

@riverpod
Future<List<Category>> categories(Ref ref) async {
  final repo = ref.watch(booksRepositoryProvider);
  return repo.getCategories();
}

@riverpod
Future<List<BannerItem>> banners(Ref ref) async {
  final repo = ref.watch(booksRepositoryProvider);
  return repo.getBanners();
}

@riverpod
Future<Book> bookDetail(Ref ref, String bookId) async {
  final repo = ref.watch(booksRepositoryProvider);
  return repo.getBookDetail(bookId);
}

@riverpod
Future<List<Book>> similarBooks(Ref ref, String bookId) async {
  final repo = ref.watch(booksRepositoryProvider);
  return repo.getSimilarBooks(bookId);
}

@riverpod
Future<List<Review>> bookReviews(Ref ref, String bookId) async {
  final repo = ref.watch(booksRepositoryProvider);
  return repo.getBookReviews(bookId);
}

@riverpod
class SearchBooks extends _$SearchBooks {
  @override
  Future<List<Book>> build(String query) async {
    if (query.isEmpty) return [];
    final repo = ref.read(booksRepositoryProvider);
    return repo.searchBooks(query: query);
  }

  Future<void> search(String query) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(booksRepositoryProvider);
      return repo.searchBooks(query: query);
    });
  }
}

@riverpod
class BooksList extends _$BooksList {
  @override
  Future<List<Book>> build({
    String? category,
    String? format,
    String? sort,
  }) async {
    final repo = ref.read(booksRepositoryProvider);
    return repo.getBooks(
      category: category,
      format: format,
      sort: sort,
    );
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    ref.invalidateSelf();
  }
}
