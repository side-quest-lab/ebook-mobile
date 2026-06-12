import 'package:e_book_library/core/network/pagination.dart';
import 'package:e_book_library/features/books/domain/entities/banner.dart';
import 'package:e_book_library/features/books/domain/entities/book.dart';
import 'package:e_book_library/features/books/domain/entities/book_list_item.dart';
import 'package:e_book_library/features/books/domain/entities/book_summary.dart';
import 'package:e_book_library/features/books/domain/entities/category.dart';
import 'package:e_book_library/features/books/domain/entities/review.dart';

abstract class BooksRepository {
  Future<List<BookListItem>> list({
    String? category,
    String? format,
    String? status,
    String? sort,
    int offset = 0,
    int limit = 20,
  });

  Future<List<BookListItem>> featured({int offset = 0, int limit = 20});

  Future<List<BookListItem>> trending({int offset = 0, int limit = 20});

  Future<Paged<BookListItem>> search({
    required String q,
    String? category,
    String? format,
    int offset = 0,
    int limit = 20,
  });

  Future<Book> detail(String id);

  Future<List<BookListItem>> similar(String id, {int offset = 0, int limit = 20});

  Future<Paged<Review>> reviews(String bookId, {int offset = 0, int limit = 20});

  Future<BookSummary> summary(String bookId);

  Future<Review> createReview(String bookId, {required int rating, String? content});

  Future<List<Category>> categories();

  Future<List<Banner>> banners();
}
