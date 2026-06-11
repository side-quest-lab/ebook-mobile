import 'package:e_book_library/features/books/data/books_api_service.dart';
import 'package:e_book_library/features/books/data/models/review_response.dart';
import 'package:e_book_library/features/books/domain/repositories/books_repository.dart';
import 'package:e_book_library/shared/domain/entities/entities.dart';

class BooksRepositoryImpl implements BooksRepository {
  final BooksApiService _apiService;

  BooksRepositoryImpl({required BooksApiService apiService})
    : _apiService = apiService;

  @override
  Future<List<Book>> getBooks({
    int page = 1,
    int limit = 20,
    String? category,
    String? format,
    String? status,
    String? sort,
  }) async {
    final response = await _apiService.getBooks(
      page: page,
      limit: limit,
      category: category,
      format: format,
      status: status,
      sort: sort,
    );
    return response.data?.map((b) => b.toEntity()).toList() ?? [];
  }

  @override
  Future<List<Book>> getFeaturedBooks({int page = 1, int limit = 20}) async {
    final response = await _apiService.getFeaturedBooks(
      page: page,
      limit: limit,
    );
    return response.data?.map((b) => b.toEntity()).toList() ?? [];
  }

  @override
  Future<List<Book>> getTrendingBooks({int page = 1, int limit = 20}) async {
    final response = await _apiService.getTrendingBooks(
      page: page,
      limit: limit,
    );
    return response.data?.map((b) => b.toEntity()).toList() ?? [];
  }

  @override
  Future<List<Book>> searchBooks({
    required String query,
    String? category,
    String? format,
    int page = 1,
    int limit = 20,
  }) async {
    final response = await _apiService.searchBooks(
      query: query,
      category: category,
      format: format,
      page: page,
      limit: limit,
    );
    return response.data?.map((b) => b.toEntity()).toList() ?? [];
  }

  @override
  Future<Book> getBookDetail(String bookId) async {
    final response = await _apiService.getBookDetail(bookId);
    return response.data!.toEntity();
  }

  @override
  Future<List<Book>> getSimilarBooks(String bookId) async {
    final response = await _apiService.getSimilarBooks(bookId);
    return response.data?.map((b) => b.toEntity()).toList() ?? [];
  }

  @override
  Future<List<Review>> getBookReviews(String bookId) async {
    final response = await _apiService.getBookReviews(bookId);
    return response.data?.map((r) => r.toEntity()).toList() ?? [];
  }

  @override
  Future<Review> createReview(
    String bookId,
    int rating,
    String? content,
  ) async {
    final response = await _apiService.createReview(
      bookId,
      CreateReviewRequest(rating: rating, content: content),
    );
    return response.data!.toEntity();
  }

  @override
  Future<List<Category>> getCategories() async {
    final response = await _apiService.getCategories();
    return response.data?.map((c) => c.toEntity()).toList() ?? [];
  }

  @override
  Future<List<BannerItem>> getBanners() async {
    final response = await _apiService.getBanners();
    return response.data
            ?.map(
              (b) => BannerItem(
                id: b.id,
                title: b.title,
                subtitle: b.subtitle,
                imageUrl: b.imageUrl,
                bookId: b.bookId,
                actionUrl: b.actionUrl,
              ),
            )
            .toList() ??
        [];
  }
}
