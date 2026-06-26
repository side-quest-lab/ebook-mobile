import 'package:hive_flutter/hive_flutter.dart';

import 'package:e_book_library/core/constants/app_constants.dart';
import 'package:e_book_library/core/network/api_envelope.dart';
import 'package:e_book_library/core/network/dio_client.dart';
import 'package:e_book_library/core/network/pagination.dart';
import 'package:e_book_library/core/storage/hive_init.dart';
import 'package:e_book_library/features/books/data/banners_api.dart';
import 'package:e_book_library/features/books/data/books_api.dart';
import 'package:e_book_library/features/books/data/categories_api.dart';
import 'package:e_book_library/features/books/domain/entities/banner.dart';
import 'package:e_book_library/features/books/domain/entities/book.dart';
import 'package:e_book_library/features/books/domain/entities/book_list_item.dart';
import 'package:e_book_library/features/books/domain/entities/category.dart';
import 'package:e_book_library/features/books/domain/entities/review.dart';
import 'package:e_book_library/features/books/domain/entities/search_suggestion.dart';
import 'package:e_book_library/features/books/domain/books_repository.dart';
import 'package:e_book_library/shared/data/cache/cache_service.dart';

class BooksRepositoryImpl implements BooksRepository {
  BooksRepositoryImpl({required DioClient dioClient})
      : _booksApi = BooksApi(dioClient),
        _categoriesApi = CategoriesApi(dioClient),
        _bannersApi = BannersApi(dioClient),
        _cache = const CacheService();

  final BooksApi _booksApi;
  final CategoriesApi _categoriesApi;
  final BannersApi _bannersApi;
  final CacheService _cache;

  @override
  Future<List<BookListItem>> list({
    String? category,
    String? format,
    String? status,
    String? sort,
    int offset = 0,
    int limit = 20,
  }) async {
    final String key = 'cache:books:list:$category:$format:$status:$sort:$offset:$limit';
    final Box<Map<dynamic, dynamic>> box = HiveInit.books;

    final Map<String, dynamic>? cached = _cache.readMap(box, key);
    final DateTime? saved = _cache.savedAt(box, key);
    final bool fresh =
        saved != null && DateTime.now().difference(saved) < AppConstants.listCacheTtl;

    if (cached != null && fresh) {
      _backgroundRefreshList(
        key,
        box,
        () => _booksApi.list(
          category: category,
          format: format,
          status: status,
          sort: sort,
          offset: offset,
          limit: limit,
        ),
      );
      return _parseBookListFromCache(cached);
    }

    try {
      final ApiEnvelope<List<BookListItem>> envelope = await _booksApi.list(
        category: category,
        format: format,
        status: status,
        sort: sort,
        offset: offset,
        limit: limit,
      );
      final List<BookListItem> items = envelope.data ?? <BookListItem>[];
      await _cache.writeMap(
        box,
        key,
        <String, dynamic>{
          'items': items.map((BookListItem e) => e.toJson()).toList(),
        },
      );
      return items;
    } on Object {
      if (cached != null) return _parseBookListFromCache(cached);
      rethrow;
    }
  }

  @override
  Future<Paged<BookListItem>> featured({int offset = 0, int limit = 20}) async {
    final String key = 'cache:books:featured:$offset:$limit';
    final Box<Map<dynamic, dynamic>> box = HiveInit.books;

    final Map<String, dynamic>? cached = _cache.readMap(box, key);
    final DateTime? saved = _cache.savedAt(box, key);
    final bool fresh =
        saved != null && DateTime.now().difference(saved) < AppConstants.listCacheTtl;

    if (cached != null && fresh) {
      _backgroundRefreshList(
        key,
        box,
        () => _booksApi.featured(offset: offset, limit: limit),
      );
      final List<BookListItem> items = _parseBookListFromCache(cached);
      return Paged<BookListItem>(
        items: items,
        total: items.length,
        limit: limit,
        offset: offset,
      );
    }

    try {
      final ApiEnvelope<List<BookListItem>> envelope =
          await _booksApi.featured(offset: offset, limit: limit);
      final List<BookListItem> items = envelope.data ?? <BookListItem>[];
      await _cache.writeMap(
        box,
        key,
        <String, dynamic>{
          'items': items.map((BookListItem e) => e.toJson()).toList(),
        },
      );
      return Paged<BookListItem>(
        items: items,
        total: envelope.meta?.total ?? items.length,
        limit: envelope.meta?.limit ?? limit,
        offset: envelope.meta?.offset ?? offset,
      );
    } on Object {
      if (cached != null) {
        final List<BookListItem> items = _parseBookListFromCache(cached);
        return Paged<BookListItem>(
          items: items,
          total: items.length,
          limit: limit,
          offset: offset,
        );
      }
      rethrow;
    }
  }

  @override
  Future<Paged<BookListItem>> trending({int offset = 0, int limit = 20}) async {
    final String key = 'cache:books:trending:$offset:$limit';
    final Box<Map<dynamic, dynamic>> box = HiveInit.books;

    final Map<String, dynamic>? cached = _cache.readMap(box, key);
    final DateTime? saved = _cache.savedAt(box, key);
    final bool fresh =
        saved != null && DateTime.now().difference(saved) < AppConstants.listCacheTtl;

    if (cached != null && fresh) {
      _backgroundRefreshList(
        key,
        box,
        () => _booksApi.trending(offset: offset, limit: limit),
      );
      final List<BookListItem> items = _parseBookListFromCache(cached);
      return Paged<BookListItem>(
        items: items,
        total: items.length,
        limit: limit,
        offset: offset,
      );
    }

    try {
      final ApiEnvelope<List<BookListItem>> envelope =
          await _booksApi.trending(offset: offset, limit: limit);
      final List<BookListItem> items = envelope.data ?? <BookListItem>[];
      await _cache.writeMap(
        box,
        key,
        <String, dynamic>{
          'items': items.map((BookListItem e) => e.toJson()).toList(),
        },
      );
      return Paged<BookListItem>(
        items: items,
        total: envelope.meta?.total ?? items.length,
        limit: envelope.meta?.limit ?? limit,
        offset: envelope.meta?.offset ?? offset,
      );
    } on Object {
      if (cached != null) {
        final List<BookListItem> items = _parseBookListFromCache(cached);
        return Paged<BookListItem>(
          items: items,
          total: items.length,
          limit: limit,
          offset: offset,
        );
      }
      rethrow;
    }
  }

  @override
  Future<List<SearchSuggestion>> searchSuggestions(String query) async {
    final ApiEnvelope<List<SearchSuggestion>> envelope =
        await _booksApi.getSearchSuggestions(query);
    return envelope.data ?? <SearchSuggestion>[];
  }

  @override
  Future<Paged<BookListItem>> search({
    required String q,
    String? category,
    String? format,
    int offset = 0,
    int limit = 20,
  }) async {
    final ApiEnvelope<List<BookListItem>> envelope = await _booksApi.search(
      q: q,
      category: category,
      format: format,
      offset: offset,
      limit: limit,
    );
    final List<BookListItem> items = envelope.data ?? <BookListItem>[];
    return Paged<BookListItem>(
      items: items,
      total: envelope.meta?.total ?? items.length,
      limit: envelope.meta?.limit ?? limit,
      offset: envelope.meta?.offset ?? offset,
    );
  }

  @override
  Future<Book> detail(String id) async {
    final String key = 'cache:book:detail:$id';
    final Box<Map<dynamic, dynamic>> box = HiveInit.bookDetail;

    final Map<String, dynamic>? cached = _cache.readMap(box, key);
    final DateTime? saved = _cache.savedAt(box, key);
    final bool fresh =
        saved != null && DateTime.now().difference(saved) < AppConstants.detailCacheTtl;

    if (cached != null && fresh) {
      _backgroundRefreshDetail(key, box, id);
      try {
        return Book.fromJson(cached);
      } on Object {
        await _cache.delete(box, key);
      }
    }

    try {
      final ApiEnvelope<Book> envelope = await _booksApi.detail(id);
      final Book book = envelope.data!;
      await _cache.writeMap(box, key, book.toJson());
      return book;
    } on Object {
      if (cached != null) return Book.fromJson(cached);
      rethrow;
    }
  }

  @override
  Future<List<BookListItem>> similar(String id, {int offset = 0, int limit = 20}) async {
    final String key = 'cache:book:similar:$id:$offset:$limit';
    final Box<Map<dynamic, dynamic>> box = HiveInit.books;

    final Map<String, dynamic>? cached = _cache.readMap(box, key);
    final DateTime? saved = _cache.savedAt(box, key);
    final bool fresh =
        saved != null && DateTime.now().difference(saved) < AppConstants.listCacheTtl;

    if (cached != null && fresh) {
      _backgroundRefreshList(
        key,
        box,
        () => _booksApi.similar(id, offset: offset, limit: limit),
      );
      return _parseBookListFromCache(cached);
    }

    try {
      final ApiEnvelope<List<BookListItem>> envelope =
          await _booksApi.similar(id, offset: offset, limit: limit);
      final List<BookListItem> items = envelope.data ?? <BookListItem>[];
      await _cache.writeMap(
        box,
        key,
        <String, dynamic>{
          'items': items.map((BookListItem e) => e.toJson()).toList(),
        },
      );
      return items;
    } on Object {
      if (cached != null) return _parseBookListFromCache(cached);
      rethrow;
    }
  }

  @override
  Future<Paged<Review>> reviews(String bookId, {int offset = 0, int limit = 20}) async {
    final ApiEnvelope<List<Review>> envelope =
        await _booksApi.reviews(bookId, offset: offset, limit: limit);
    final List<Review> items = envelope.data ?? <Review>[];
    return Paged<Review>(
      items: items,
      total: envelope.meta?.total ?? items.length,
      limit: envelope.meta?.limit ?? limit,
      offset: envelope.meta?.offset ?? offset,
    );
  }

  @override
  Future<Review> createReview(String bookId, {required int rating, String? content}) {
    return _booksApi.createReview(bookId, rating: rating, content: content).then(
      (ApiEnvelope<Review> envelope) => envelope.data!,
    );
  }
@override
  Future<Paged<Category>> categories({
    int offset = 0,
    int limit = 20,
  }) async {
    final String key = 'cache:categories:all:$offset:$limit';
    final Box<Map<dynamic, dynamic>> box = HiveInit.categories;

    final Map<String, dynamic>? cached = _cache.readMap(box, key);
    final DateTime? saved = _cache.savedAt(box, key);
    final bool fresh =
        saved != null && DateTime.now().difference(saved) < AppConstants.listCacheTtl;

    if (cached != null && fresh) {
      _backgroundRefreshCategories(key, box, offset, limit);
      return _parseCategoryPagedFromCache(cached, offset, limit);
    }

    try {
      final ApiEnvelope<Paged<Category>> envelope =
          await _categoriesApi.getAll(offset: offset, limit: limit);
      final Paged<Category> paged = envelope.data ??
          Paged<Category>(items: <Category>[], total: 0, limit: limit, offset: offset);
      await _cache.writeMap(
        box,
        key,
        <String, dynamic>{
          'items': paged.items.map((Category e) => e.toJson()).toList(),
        },
      );
      return paged;
    } on Object {
      if (cached != null) return _parseCategoryPagedFromCache(cached, offset, limit);
      rethrow;
    }
  }

  @override
  Future<List<Banner>> banners() async {
    const String key = 'cache:banners:active';
    final Box<Map<dynamic, dynamic>> box = HiveInit.banners;

    final Map<String, dynamic>? cached = _cache.readMap(box, key);
    final DateTime? saved = _cache.savedAt(box, key);
    final bool fresh =
        saved != null && DateTime.now().difference(saved) < AppConstants.listCacheTtl;

    if (cached != null && fresh) {
      _backgroundRefreshBanners(key, box);
      return _parseBannerListFromCache(cached);
    }

    try {
      final ApiEnvelope<List<Banner>> envelope = await _bannersApi.getActive();
      final List<Banner> items = envelope.data ?? <Banner>[];
      await _cache.writeMap(
        box,
        key,
        <String, dynamic>{
          'items': items.map((Banner e) => e.toJson()).toList(),
        },
      );
      return items;
    } on Object {
      if (cached != null) return _parseBannerListFromCache(cached);
      rethrow;
    }
  }

  void _backgroundRefreshList(
    String key,
    Box<Map<dynamic, dynamic>> box,
    Future<ApiEnvelope<List<BookListItem>>> Function() fetch,
  ) {
    fetch().then((ApiEnvelope<List<BookListItem>> envelope) {
      final List<BookListItem> items = envelope.data ?? <BookListItem>[];
      _cache.writeMap(
        box,
        key,
        <String, dynamic>{
          'items': items.map((BookListItem e) => e.toJson()).toList(),
        },
      );
    }).ignore();
  }

  void _backgroundRefreshDetail(
    String key,
    Box<Map<dynamic, dynamic>> box,
    String id,
  ) {
    _booksApi.detail(id).then((ApiEnvelope<Book> envelope) {
      final Book book = envelope.data!;
      _cache.writeMap(box, key, book.toJson());
    }).ignore();
  }

  void _backgroundRefreshCategories(
    String key,
    Box<Map<dynamic, dynamic>> box,
    int offset,
    int limit,
  ) {
    _categoriesApi
        .getAll(offset: offset, limit: limit)
        .then((ApiEnvelope<Paged<Category>> envelope) {
      final Paged<Category> paged = envelope.data ??
          Paged<Category>(
            items: <Category>[],
            total: 0,
            limit: limit,
            offset: offset,
          );
      _cache.writeMap(
        box,
        key,
        <String, dynamic>{
          'items': paged.items.map((Category e) => e.toJson()).toList(),
        },
      );
    }).ignore();
  }

  void _backgroundRefreshBanners(
    String key,
    Box<Map<dynamic, dynamic>> box,
  ) {
    _bannersApi.getActive().then((ApiEnvelope<List<Banner>> envelope) {
      final List<Banner> items = envelope.data ?? <Banner>[];
      _cache.writeMap(
        box,
        key,
        <String, dynamic>{
          'items': items.map((Banner e) => e.toJson()).toList(),
        },
      );
    }).ignore();
  }

  List<BookListItem> _parseBookListFromCache(Map<String, dynamic> cached) {
    final dynamic rawItems = cached['items'];
    if (rawItems is List) {
      return rawItems
          .map((dynamic e) {
            try {
              return BookListItem.fromJson(
                (e as Map).cast<String, dynamic>(),
              );
            } on Object {
              return const BookListItem(id: '', title: '', author: '');
            }
          })
          .where((BookListItem item) => item.id.isNotEmpty)
          .toList();
    }
    return <BookListItem>[];
  }

  List<Category> _parseCategoryListFromCache(Map<String, dynamic> cached) {
    final dynamic rawItems = cached['items'];
    if (rawItems is List) {
      return rawItems
          .map((dynamic e) {
            try {
              return Category.fromJson((e as Map).cast<String, dynamic>());
            } on Object {
              return const Category(id: '', name: '');
            }
          })
          .where((Category item) => item.id.isNotEmpty)
          .toList();
    }
    return <Category>[];
  }

  Paged<Category> _parseCategoryPagedFromCache(
    Map<String, dynamic> cached,
    int offset,
    int limit,
  ) {
    final List<Category> items = _parseCategoryListFromCache(cached);
    return Paged<Category>(
      items: items,
      total: items.length,
      limit: limit,
      offset: offset,
    );
  }

  List<Banner> _parseBannerListFromCache(Map<String, dynamic> cached) {
    final dynamic rawItems = cached['items'];
    if (rawItems is List) {
      return rawItems
          .map((dynamic e) {
            try {
              return Banner.fromJson((e as Map).cast<String, dynamic>());
            } on Object {
              return const Banner(id: '', title: '', imageUrl: '');
            }
          })
          .where((Banner item) => item.id.isNotEmpty)
          .toList();
    }
    return <Banner>[];
  }
}
