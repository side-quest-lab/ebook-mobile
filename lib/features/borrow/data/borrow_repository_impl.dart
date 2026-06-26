import 'package:hive_flutter/hive_flutter.dart';

import 'package:e_book_library/core/constants/app_constants.dart';
import 'package:e_book_library/core/network/api_envelope.dart';
import 'package:e_book_library/core/network/dio_client.dart';
import 'package:e_book_library/core/network/pagination.dart';
import 'package:e_book_library/core/storage/hive_init.dart';
import 'package:e_book_library/features/borrow/data/borrow_api.dart';
import 'package:e_book_library/features/borrow/domain/borrow_repository.dart';
import 'package:e_book_library/features/borrow/domain/entities/borrow.dart';
import 'package:e_book_library/features/borrow/domain/entities/borrow_limits.dart';
import 'package:e_book_library/shared/data/cache/cache_service.dart';

class BorrowRepositoryImpl implements BorrowRepository {
  BorrowRepositoryImpl({
    required DioClient dioClient,
    required CacheService cache,
  })  : _api = BorrowApi(dioClient),
        _cache = cache;

  final BorrowApi _api;
  final CacheService _cache;

  static const String _limitsKey = 'cache:borrows:limits';
  static const String _activeKey = 'cache:borrows:active';

  String _historyCacheKey(String? status, int offset, int limit) =>
      'cache:borrows:history:${status ?? 'all'}:$offset:$limit';

  @override
  Future<Borrow> getBorrow(String id) async {
    final ApiEnvelope<Borrow> envelope = await _api.getBorrow(id);
    return envelope.data!;
  }

  @override
  Future<BorrowLimits> getLimits() async {
    final Box<Map<dynamic, dynamic>> box = HiveInit.borrowsActive;
    final Map<String, dynamic>? cached = _cache.readMap(box, _limitsKey);
    final DateTime? saved = _cache.savedAt(box, _limitsKey);
    final bool fresh = saved != null &&
        DateTime.now().difference(saved) < AppConstants.detailCacheTtl;

    if (cached != null && fresh) {
      _backgroundRefreshLimits(box);
      return _parseLimitsFromCache(cached);
    }

    try {
      final ApiEnvelope<BorrowLimits> envelope = await _api.getLimits();
      final BorrowLimits limits = envelope.data!;
      await _cache.writeMap(
        box,
        _limitsKey,
        <String, dynamic>{'limits': limits.toJson()},
      );
      return limits;
    } on Object {
      if (cached != null) return _parseLimitsFromCache(cached);
      rethrow;
    }
  }
@override
  Future<Paged<Borrow>> getActive({int offset = 0, int limit = 20}) async {
    final String key = '$_activeKey:$offset:$limit';
    final Box<Map<dynamic, dynamic>> box = HiveInit.borrowsActive;
    final Map<String, dynamic>? cached = _cache.readMap(box, key);
    final DateTime? saved = _cache.savedAt(box, key);
    final bool fresh = saved != null &&
        DateTime.now().difference(saved) < AppConstants.listCacheTtl;

    if (cached != null && fresh) {
      _backgroundRefreshActive(key, box, offset, limit);
      return _parsePagedBorrowListFromCache(cached, offset, limit);
    }

    try {
      final ApiEnvelope<Paged<Borrow>> envelope = await _api.getActive(
        offset: offset,
        limit: limit,
      );
      final Paged<Borrow> paged = envelope.data ??
          Paged<Borrow>(
            items: <Borrow>[],
            total: 0,
            limit: limit,
            offset: offset,
          );
      await _cache.writeMap(
        box,
        key,
        <String, dynamic>{
          'items': paged.items.map((Borrow e) => e.toJson()).toList(),
        },
      );
      return paged;
    } on Object {
      if (cached != null) {
        return _parsePagedBorrowListFromCache(cached, offset, limit);
      }
      rethrow;
    }
  }

  @override
  Future<Paged<Borrow>> getHistory({
    String? status,
    int offset = 0,
    int limit = 20,
  }) async {
    final String key = _historyCacheKey(status, offset, limit);
    final Box<Map<dynamic, dynamic>> box = HiveInit.borrowsHistory;

    final Map<String, dynamic>? cached = _cache.readMap(box, key);
    final DateTime? saved = _cache.savedAt(box, key);
    final bool fresh = saved != null &&
        DateTime.now().difference(saved) < AppConstants.listCacheTtl;

    if (cached != null && fresh) {
      _backgroundRefreshHistory(key, box, status, offset, limit);
      return _parsePagedBorrowListFromCache(cached, offset, limit);
    }

    try {
      final ApiEnvelope<Paged<Borrow>> envelope = await _api.getHistory(
        status: status,
        offset: offset,
        limit: limit,
      );
      final Paged<Borrow> paged = envelope.data ??
          Paged<Borrow>(
            items: <Borrow>[],
            total: 0,
            limit: limit,
            offset: offset,
          );
      await _cache.writeMap(
        box,
        key,
        <String, dynamic>{
          'items': paged.items.map((Borrow e) => e.toJson()).toList(),
        },
      );
      return paged;
    } on Object {
      if (cached != null) {
        return _parsePagedBorrowListFromCache(cached, offset, limit);
      }
      rethrow;
    }
  }

  @override
  Future<Borrow> createBorrow({
    required String bookId,
    required String formatType,
    String? copyId,
  }) async {
    final ApiEnvelope<Borrow> envelope = await _api.createBorrow(
      bookId: bookId,
      formatType: formatType,
      copyId: copyId,
    );
    await _invalidateActiveCaches();
    return envelope.data!;
  }

  @override
  Future<Borrow> returnBorrow(String id) async {
    final ApiEnvelope<Borrow> envelope = await _api.returnBorrow(id);
    await _invalidateActiveCaches();
    return envelope.data!;
  }

  @override
  Future<Borrow> renewBorrow(String id) async {
    final ApiEnvelope<Borrow> envelope = await _api.renewBorrow(id);
    await _invalidateActiveCaches();
    return envelope.data!;
  }

  Future<void> _invalidateActiveCaches() async {
    final Box<Map<dynamic, dynamic>> box = HiveInit.borrowsActive;
    await Future.wait(<Future<void>>[
      _cache.delete(box, _activeKey),
      _cache.delete(box, _limitsKey),
    ]);
    await _invalidateAllHistory();
  }

  Future<void> _invalidateAllHistory() async {
    final Box<Map<dynamic, dynamic>> box = HiveInit.borrowsHistory;
    await box.clear();
  }

  void _backgroundRefreshLimits(Box<Map<dynamic, dynamic>> box) {
    _api.getLimits().then((ApiEnvelope<BorrowLimits> envelope) {
      final BorrowLimits limits = envelope.data!;
      _cache.writeMap(
        box,
        _limitsKey,
        <String, dynamic>{'limits': limits.toJson()},
      );
    }).ignore();
  }

  void _backgroundRefreshActive(
    String key,
    Box<Map<dynamic, dynamic>> box,
    int offset,
    int limit,
  ) {
    _api.getActive(offset: offset, limit: limit).then(
      (ApiEnvelope<Paged<Borrow>> envelope) {
        final Paged<Borrow> paged = envelope.data ??
            Paged<Borrow>(
              items: <Borrow>[],
              total: 0,
              limit: limit,
              offset: offset,
            );
        _cache.writeMap(
          box,
          key,
          <String, dynamic>{
            'items': paged.items.map((Borrow e) => e.toJson()).toList(),
          },
        );
      },
    ).ignore();
  }

  void _backgroundRefreshHistory(
    String key,
    Box<Map<dynamic, dynamic>> box,
    String? status,
    int offset,
    int limit,
  ) {
    _api
        .getHistory(status: status, offset: offset, limit: limit)
        .then((ApiEnvelope<Paged<Borrow>> envelope) {
      final Paged<Borrow> paged = envelope.data ??
          Paged<Borrow>(
            items: <Borrow>[],
            total: 0,
            limit: limit,
            offset: offset,
          );
      _cache.writeMap(
        box,
        key,
        <String, dynamic>{
          'items': paged.items.map((Borrow e) => e.toJson()).toList(),
        },
      );
    }).ignore();
  }

  BorrowLimits _parseLimitsFromCache(Map<String, dynamic> cached) {
    final dynamic rawLimits = cached['limits'];
    if (rawLimits is Map) {
      try {
        return BorrowLimits.fromJson(rawLimits.cast<String, dynamic>());
      } on Object {
        return const BorrowLimits(
          tier: '',
          maxPhysicalBooks: 0,
          maxDigitalBooks: 0,
          maxTotalBorrows: 0,
          maxRenewals: 0,
          borrowDurationDays: 0,
          dailyLateFee: 0.0,
          maxFeePerBook: 0.0,
          replacementFee: 0.0,
        );
      }
    }
    return const BorrowLimits(
      tier: '',
      maxPhysicalBooks: 0,
      maxDigitalBooks: 0,
      maxTotalBorrows: 0,
      maxRenewals: 0,
      borrowDurationDays: 0,
      dailyLateFee: 0.0,
      maxFeePerBook: 0.0,
      replacementFee: 0.0,
    );
  }

  List<Borrow> _parseBorrowListFromCache(Map<String, dynamic> cached) {
    final dynamic rawItems = cached['items'];
    if (rawItems is List) {
      return rawItems
          .map((dynamic e) {
            try {
              return Borrow.fromJson((e as Map).cast<String, dynamic>());
            } on Object {
              return const Borrow(
                id: '',
                bookId: '',
                bookTitle: '',
                bookAuthor: '',
                formatType: '',
                status: '',
                borrowedAt: '',
                dueDate: '',
              );
            }
          })
          .where((Borrow item) => item.id.isNotEmpty)
          .toList();
    }
    return <Borrow>[];
  }

  Paged<Borrow> _parsePagedBorrowListFromCache(
    Map<String, dynamic> cached,
    int offset,
    int limit,
  ) {
    final List<Borrow> items = _parseBorrowListFromCache(cached);
    return Paged<Borrow>(
      items: items,
      total: items.length,
      limit: limit,
      offset: offset,
    );
  }
}
