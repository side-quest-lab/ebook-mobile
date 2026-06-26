import 'package:e_book_library/core/constants/api_constants.dart';
import 'package:e_book_library/core/network/api_envelope.dart';
import 'package:e_book_library/core/network/dio_client.dart';
import 'package:e_book_library/features/books/domain/entities/book.dart';
import 'package:e_book_library/features/books/domain/entities/book_list_item.dart';
import 'package:e_book_library/features/books/domain/entities/review.dart';
import 'package:e_book_library/features/books/domain/entities/search_suggestion.dart';

class BooksApi {
  BooksApi(this._dio);

  final DioClient _dio;

  Future<ApiEnvelope<List<BookListItem>>> list({
    String? category,
    String? format,
    String? status,
    String? sort,
    int offset = 0,
    int limit = 20,
  }) {
    final Map<String, dynamic> params = <String, dynamic>{
      'offset': offset,
      'limit': limit,
    };
    if (category != null) params['category'] = category;
    if (format != null) params['format'] = format;
    if (status != null) params['status'] = status;
    if (sort != null) params['sort'] = sort;
    return _dio.send<List<BookListItem>>(
      () => _dio.raw.get<dynamic>(
        ApiConstants.books,
        queryParameters: params,
      ),
      parseData: (dynamic raw) {
        if (raw is List) {
          return raw
              .map((dynamic e) =>
                  BookListItem.fromJson((e as Map).cast<String, dynamic>()))
              .toList();
        }
        return <BookListItem>[];
      },
    );
  }

  Future<ApiEnvelope<List<BookListItem>>> featured({
    int offset = 0,
    int limit = 20,
  }) {
    return _dio.send<List<BookListItem>>(
      () => _dio.raw.get<dynamic>(
        ApiConstants.featuredBooks,
        queryParameters: <String, dynamic>{'offset': offset, 'limit': limit},
      ),
      parseData: (dynamic raw) {
        if (raw is List) {
          return raw
              .map((dynamic e) =>
                  BookListItem.fromJson((e as Map).cast<String, dynamic>()))
              .toList();
        }
        return <BookListItem>[];
      },
    );
  }

  Future<ApiEnvelope<List<BookListItem>>> trending({
    int offset = 0,
    int limit = 20,
  }) {
    return _dio.send<List<BookListItem>>(
      () => _dio.raw.get<dynamic>(
        ApiConstants.trendingBooks,
        queryParameters: <String, dynamic>{'offset': offset, 'limit': limit},
      ),
      parseData: (dynamic raw) {
        if (raw is List) {
          return raw
              .map((dynamic e) =>
                  BookListItem.fromJson((e as Map).cast<String, dynamic>()))
              .toList();
        }
        return <BookListItem>[];
      },
    );
  }

  Future<ApiEnvelope<List<BookListItem>>> search({
    required String q,
    String? category,
    String? format,
    int offset = 0,
    int limit = 20,
  }) {
    final Map<String, dynamic> params = <String, dynamic>{
      'q': q,
      'offset': offset,
      'limit': limit,
    };
    if (category != null) params['category'] = category;
    if (format != null) params['format'] = format;
    return _dio.send<List<BookListItem>>(
      () => _dio.raw.get<dynamic>(
        ApiConstants.searchBooks,
        queryParameters: params,
      ),
      parseData: (dynamic raw) {
        if (raw is List) {
          return raw
              .map((dynamic e) =>
                  BookListItem.fromJson((e as Map).cast<String, dynamic>()))
              .toList();
        }
        return <BookListItem>[];
      },
    );
  }

  Future<ApiEnvelope<Book>> detail(String id) {
    return _dio.send<Book>(
      () => _dio.raw.get<dynamic>(ApiConstants.bookById(id)),
      parseData: (dynamic raw) =>
          Book.fromJson((raw as Map).cast<String, dynamic>()),
    );
  }

  Future<ApiEnvelope<List<BookListItem>>> similar(
    String id, {
    int offset = 0,
    int limit = 20,
  }) {
    return _dio.send<List<BookListItem>>(
      () => _dio.raw.get<dynamic>(
        ApiConstants.similarBooks(id),
        queryParameters: <String, dynamic>{'offset': offset, 'limit': limit},
      ),
      parseData: (dynamic raw) {
        if (raw is List) {
          return raw
              .map((dynamic e) =>
                  BookListItem.fromJson((e as Map).cast<String, dynamic>()))
              .toList();
        }
        return <BookListItem>[];
      },
    );
  }

  Future<ApiEnvelope<List<Review>>> reviews(
    String bookId, {
    int offset = 0,
    int limit = 20,
  }) {
    return _dio.send<List<Review>>(
      () => _dio.raw.get<dynamic>(
        ApiConstants.bookReviews(bookId),
        queryParameters: <String, dynamic>{'offset': offset, 'limit': limit},
      ),
      parseData: (dynamic raw) {
        if (raw is List) {
          return raw
              .map((dynamic e) =>
                  Review.fromJson((e as Map).cast<String, dynamic>()))
              .toList();
        }
        return <Review>[];
      },
    );
  }

  Future<ApiEnvelope<List<SearchSuggestion>>> getSearchSuggestions(String q) {
    return _dio.send<List<SearchSuggestion>>(
      () => _dio.raw.get<dynamic>(
        ApiConstants.searchSuggestions,
        queryParameters: <String, dynamic>{'q': q},
      ),
      parseData: (dynamic raw) {
        if (raw is List) {
          return raw
              .map((dynamic e) => SearchSuggestion.fromJson(
                    (e as Map).cast<String, dynamic>(),
                  ))
              .toList();
        }
        return <SearchSuggestion>[];
      },
    );
  }

  Future<ApiEnvelope<Review>> createReview(
    String bookId, {
    required int rating,
    String? content,
  }) {
    final Map<String, dynamic> data = <String, dynamic>{'rating': rating};
    if (content != null) data['content'] = content;
    return _dio.send<Review>(
      () => _dio.raw.post<dynamic>(
        ApiConstants.bookReview(bookId),
        data: data,
      ),
      parseData: (dynamic raw) =>
          Review.fromJson((raw as Map).cast<String, dynamic>()),
    );
  }
}
