import 'package:equatable/equatable.dart';
import 'package:e_book_library/shared/domain/entities/entities.dart';

class BannerItem extends Equatable {
  final String id;
  final String title;
  final String? subtitle;
  final String imageUrl;
  final String? bookId;
  final String? actionUrl;

  const BannerItem({
    required this.id,
    required this.title,
    this.subtitle,
    required this.imageUrl,
    this.bookId,
    this.actionUrl,
  });

  @override
  List<Object?> get props => [id];
}

abstract class BooksRepository {
  Future<List<Book>> getBooks({
    int page = 1,
    int limit = 20,
    String? category,
    String? format,
    String? status,
    String? sort,
  });

  Future<List<Book>> getFeaturedBooks({int page = 1, int limit = 20});

  Future<List<Book>> getTrendingBooks({int page = 1, int limit = 20});

  Future<List<Book>> searchBooks({
    required String query,
    String? category,
    String? format,
    int page = 1,
    int limit = 20,
  });

  Future<Book> getBookDetail(String bookId);

  Future<List<Book>> getSimilarBooks(String bookId);

  Future<List<Review>> getBookReviews(String bookId);

  Future<Review> createReview(String bookId, int rating, String? content);

  Future<List<Category>> getCategories();

  Future<List<BannerItem>> getBanners();
}
