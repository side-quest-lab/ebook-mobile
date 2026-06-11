import 'package:dio/dio.dart';
import 'package:e_book_library/core/constants/app_constants.dart';
import 'package:e_book_library/features/auth/data/models/api_response.dart';
import 'package:e_book_library/features/books/data/models/book_response.dart';
import 'package:e_book_library/features/books/data/models/category_response.dart';
import 'package:e_book_library/features/books/data/models/banner_response.dart';
import 'package:e_book_library/features/books/data/models/review_response.dart';

class BooksApiService {
  final Dio _dio;

  const BooksApiService({required Dio dio}) : _dio = dio;

  Future<ApiResponse<List<BookResponse>>> getBooks({
    int page = 1,
    int limit = 20,
    String? category,
    String? format,
    String? status,
    String? sort,
  }) async {
    final queryParameters = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (category != null) 'category': category,
      if (format != null) 'format': format,
      if (status != null) 'status': status,
      if (sort != null) 'sort': sort,
    };

    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.books,
      queryParameters: queryParameters,
    );
    return _parseListResponse(response.data, BookResponse.fromJson);
  }

  Future<ApiResponse<List<BookResponse>>> getFeaturedBooks({
    int page = 1,
    int limit = 20,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.featuredBooks,
      queryParameters: {'page': page, 'limit': limit},
    );
    return _parseListResponse(response.data, BookResponse.fromJson);
  }

  Future<ApiResponse<List<BookResponse>>> getTrendingBooks({
    int page = 1,
    int limit = 20,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.trendingBooks,
      queryParameters: {'page': page, 'limit': limit},
    );
    return _parseListResponse(response.data, BookResponse.fromJson);
  }

  Future<ApiResponse<List<BookResponse>>> searchBooks({
    required String query,
    String? category,
    String? format,
    int page = 1,
    int limit = 20,
  }) async {
    final queryParameters = <String, dynamic>{
      'q': query,
      'page': page,
      'limit': limit,
      if (category != null) 'category': category,
      if (format != null) 'format': format,
    };

    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.searchBooks,
      queryParameters: queryParameters,
    );
    return _parseListResponse(response.data, BookResponse.fromJson);
  }

  Future<ApiResponse<BookResponse>> getBookDetail(String bookId) async {
    final path = ApiConstants.bookDetail.replaceAll('{id}', bookId);
    final response = await _dio.get<Map<String, dynamic>>(path);
    return ApiResponse.fromJson(
      response.data!,
      (data) => BookResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<ApiResponse<List<BookResponse>>> getSimilarBooks(
    String bookId, {
    int page = 1,
    int limit = 10,
  }) async {
    final path =
        ApiConstants.similarBooks.replaceAll('{id}', bookId);
    final response = await _dio.get<Map<String, dynamic>>(
      path,
      queryParameters: {'page': page, 'limit': limit},
    );
    return _parseListResponse(response.data, BookResponse.fromJson);
  }

  Future<ApiResponse<List<ReviewResponse>>> getBookReviews(
    String bookId, {
    int page = 1,
    int limit = 20,
  }) async {
    final path = ApiConstants.bookReviews.replaceAll('{id}', bookId);
    final response = await _dio.get<Map<String, dynamic>>(
      path,
      queryParameters: {'page': page, 'limit': limit},
    );
    return _parseListResponse(response.data, ReviewResponse.fromJson);
  }

  Future<ApiResponse<ReviewResponse>> createReview(
    String bookId,
    CreateReviewRequest request,
  ) async {
    final path = ApiConstants.createReview.replaceAll('{id}', bookId);
    final response = await _dio.post<Map<String, dynamic>>(
      path,
      data: request.toJson(),
    );
    return ApiResponse.fromJson(
      response.data!,
      (data) => ReviewResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<ApiResponse<List<CategoryResponse>>> getCategories() async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.categories,
    );
    return _parseListResponse(response.data, CategoryResponse.fromJson);
  }

  Future<ApiResponse<List<BannerResponse>>> getBanners() async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.banners,
    );
    return _parseListResponse(response.data, BannerResponse.fromJson);
  }

  ApiResponse<List<T>> _parseListResponse<T>(
    Map<String, dynamic>? data,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (data == null) {
      throw Exception('Empty response from server');
    }
    return ApiResponse<List<T>>(
      status: StatusObject.fromJson(data['status'] as Map<String, dynamic>),
      data: (data['data'] as List<dynamic>)
          .map((item) => fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}
