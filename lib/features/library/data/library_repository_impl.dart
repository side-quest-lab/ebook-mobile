import 'package:hive_flutter/hive_flutter.dart';

import 'package:e_book_library/core/constants/app_constants.dart';
import 'package:e_book_library/core/network/api_envelope.dart';
import 'package:e_book_library/core/network/dio_client.dart';
import 'package:e_book_library/core/network/pagination.dart';
import 'package:e_book_library/core/storage/hive_init.dart';
import 'package:e_book_library/features/library/data/library_api.dart';
import 'package:e_book_library/features/library/domain/entities/continue_reading_item.dart';
import 'package:e_book_library/features/library/domain/entities/user_library_item.dart';
import 'package:e_book_library/features/library/domain/library_repository.dart';
import 'package:e_book_library/shared/data/cache/cache_service.dart';

class LibraryRepositoryImpl implements LibraryRepository {
  LibraryRepositoryImpl({
    required DioClient dioClient,
    required CacheService cache,
  })  : _api = LibraryApi(dioClient),
        _cache = cache;

  final LibraryApi _api;
  final CacheService _cache;

  static const String _continueReadingKey = 'cache:user:continue-reading';

  String _libraryCacheKey(String? shelfType, int offset, int limit) =>
      'cache:user:library:${shelfType ?? 'all'}:$offset:$limit';

  @override
  Future<Paged<UserLibraryItem>> getLibrary({
    String? shelfType,
    int offset = 0,
    int limit = 20,
  }) async {
    final String key = _libraryCacheKey(shelfType, offset, limit);
    final Box<Map<dynamic, dynamic>> box = HiveInit.library;

    final Map<String, dynamic>? cached = _cache.readMap(box, key);
    final DateTime? saved = _cache.savedAt(box, key);
    final bool fresh = saved != null &&
        DateTime.now().difference(saved) < AppConstants.listCacheTtl;

    if (cached != null && fresh) {
      _backgroundRefreshLibrary(key, box, shelfType, offset, limit);
      return _parseLibraryPagedFromCache(cached, offset, limit);
    }

    try {
      final ApiEnvelope<Paged<UserLibraryItem>> envelope =
          await _api.getLibrary(
        shelfType: shelfType,
        offset: offset,
        limit: limit,
      );
      final Paged<UserLibraryItem> paged = envelope.data ??
          Paged<UserLibraryItem>(
            items: <UserLibraryItem>[],
            total: 0,
            limit: limit,
            offset: offset,
          );
      await _cache.writeMap(
        box,
        key,
        <String, dynamic>{
          'items': paged.items.map((UserLibraryItem e) => e.toJson()).toList(),
        },
      );
      return paged;
    } on Object {
      if (cached != null) {
        return _parseLibraryPagedFromCache(cached, offset, limit);
      }
      rethrow;
    }
  }

  @override
  Future<UserLibraryItem> addToLibrary({
    required String bookId,
    required String shelfType,
  }) async {
    final ApiEnvelope<UserLibraryItem> envelope = await _api.addToLibrary(
      bookId: bookId,
      shelfType: shelfType,
    );
    await _invalidateLibraryCache(shelfType);
    return envelope.data!;
  }

  @override
  Future<void> removeFromLibrary(
    String bookId, {
    required String shelfType,
  }) async {
    await _api.removeFromLibrary(bookId, shelfType: shelfType);
    await _invalidateLibraryCache(shelfType);
  }

  @override
  Future<void> upsertReadingProgress({
    required String bookId,
    int? currentPage,
    int? currentChapter,
    double? progressPercent,
    int? durationSeconds,
    String? status,
  }) async {
    await _api.upsertReadingProgress(
      bookId: bookId,
      currentPage: currentPage,
      currentChapter: currentChapter,
      progressPercent: progressPercent,
      durationSeconds: durationSeconds,
      status: status,
    );
    final Box<Map<dynamic, dynamic>> box = HiveInit.continueReading;
    await _cache.delete(box, _continueReadingKey);
  }

  @override
  Future<void> setShelves({
    required String bookId,
    required Set<String> shelves,
  }) async {
    await _api.setShelves(bookId: bookId, shelves: shelves);
    for (final String shelf in <String>['reading', 'finished', 'want_to_read', 'favorites']) {
      await _invalidateLibraryCache(shelf);
    }
  }

  @override
  Future<List<ContinueReadingItem>> getContinueReading() async {
    final Box<Map<dynamic, dynamic>> box = HiveInit.continueReading;

    final Map<String, dynamic>? cached = _cache.readMap(box, _continueReadingKey);
    final DateTime? saved = _cache.savedAt(box, _continueReadingKey);
    final bool fresh = saved != null &&
        DateTime.now().difference(saved) < AppConstants.listCacheTtl;

    if (cached != null && fresh) {
      _backgroundRefreshContinueReading(box);
      return _parseContinueReadingListFromCache(cached);
    }

    try {
      final ApiEnvelope<List<ContinueReadingItem>> envelope =
          await _api.getContinueReading();
      final List<ContinueReadingItem> items =
          envelope.data ?? <ContinueReadingItem>[];
      await _cache.writeMap(
        box,
        _continueReadingKey,
        <String, dynamic>{
          'items': items.map((ContinueReadingItem e) => e.toJson()).toList(),
        },
      );
      return items;
    } on Object {
      if (cached != null) return _parseContinueReadingListFromCache(cached);
      rethrow;
    }
  }

  Future<void> _invalidateLibraryCache(String shelfType) async {
    final Box<Map<dynamic, dynamic>> box = HiveInit.library;
    final List<dynamic> keys = box.keys.toList();
    await Future.wait(
      keys.map((dynamic k) => _cache.delete(box, k.toString())),
    );
  }

  void _backgroundRefreshLibrary(
    String key,
    Box<Map<dynamic, dynamic>> box,
    String? shelfType,
    int offset,
    int limit,
  ) {
    _api
        .getLibrary(shelfType: shelfType, offset: offset, limit: limit)
        .then((ApiEnvelope<Paged<UserLibraryItem>> envelope) {
      final Paged<UserLibraryItem> paged = envelope.data ??
          Paged<UserLibraryItem>(
            items: <UserLibraryItem>[],
            total: 0,
            limit: limit,
            offset: offset,
          );
      _cache.writeMap(
        box,
        key,
        <String, dynamic>{
          'items': paged.items.map((UserLibraryItem e) => e.toJson()).toList(),
        },
      );
    }).ignore();
  }

  void _backgroundRefreshContinueReading(Box<Map<dynamic, dynamic>> box) {
    _api.getContinueReading().then((ApiEnvelope<List<ContinueReadingItem>> envelope) {
      final List<ContinueReadingItem> items =
          envelope.data ?? <ContinueReadingItem>[];
      _cache.writeMap(
        box,
        _continueReadingKey,
        <String, dynamic>{
          'items': items.map((ContinueReadingItem e) => e.toJson()).toList(),
        },
      );
    }).ignore();
  }

  List<UserLibraryItem> _parseLibraryListFromCache(
    Map<String, dynamic> cached,
  ) {
    final dynamic rawItems = cached['items'];
    if (rawItems is List) {
      return rawItems
          .map((dynamic e) {
            try {
              return UserLibraryItem.fromJson(
                (e as Map).cast<String, dynamic>(),
              );
            } on Object {
              return const UserLibraryItem(
                id: '',
                bookId: '',
                shelfType: '',
                addedAt: '',
              );
            }
          })
          .where((UserLibraryItem item) => item.bookId.isNotEmpty)
          .toList();
    }
    return <UserLibraryItem>[];
  }

  Paged<UserLibraryItem> _parseLibraryPagedFromCache(
    Map<String, dynamic> cached,
    int offset,
    int limit,
  ) {
    final List<UserLibraryItem> items = _parseLibraryListFromCache(cached);
    return Paged<UserLibraryItem>(
      items: items,
      total: items.length,
      limit: limit,
      offset: offset,
    );
  }

  List<ContinueReadingItem> _parseContinueReadingListFromCache(
    Map<String, dynamic> cached,
  ) {
    final dynamic rawItems = cached['items'];
    if (rawItems is List) {
      return rawItems
          .map((dynamic e) {
            try {
              return ContinueReadingItem.fromJson(
                (e as Map).cast<String, dynamic>(),
              );
            } on Object {
              return const ContinueReadingItem(
                bookId: '',
                title: '',
                author: '',
              );
            }
          })
          .where((ContinueReadingItem item) => item.bookId.isNotEmpty)
          .toList();
    }
    return <ContinueReadingItem>[];
  }
}
