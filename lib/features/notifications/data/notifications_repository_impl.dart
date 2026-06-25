import 'package:hive_flutter/hive_flutter.dart';

import 'package:e_book_library/core/constants/app_constants.dart';
import 'package:e_book_library/core/network/api_envelope.dart';
import 'package:e_book_library/core/network/dio_client.dart';
import 'package:e_book_library/core/storage/hive_init.dart';
import 'package:e_book_library/features/notifications/data/notifications_api.dart';
import 'package:e_book_library/features/notifications/domain/entities/notification.dart';
import 'package:e_book_library/features/notifications/domain/entities/unread_count.dart';
import 'package:e_book_library/features/notifications/domain/notifications_repository.dart';
import 'package:e_book_library/shared/data/cache/cache_service.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  NotificationsRepositoryImpl({
    required DioClient dioClient,
    required CacheService cache,
  })  : _api = NotificationsApi(dioClient),
        _cache = cache;

  final NotificationsApi _api;
  final CacheService _cache;

  String _cacheKey(bool unread, int offset, int limit) =>
      'cache:notifications:unread_$unread:$offset:$limit';

  @override
  Future<List<Notification>> list({
    bool unread = false,
    int offset = 0,
    int limit = 20,
  }) async {
    final String key = _cacheKey(unread, offset, limit);
    final Box<Map<dynamic, dynamic>> box = HiveInit.notifications;

    final Map<String, dynamic>? cached = _cache.readMap(box, key);
    final DateTime? saved = _cache.savedAt(box, key);
    final bool fresh = saved != null &&
        DateTime.now().difference(saved) < AppConstants.listCacheTtl;

    if (cached != null && fresh) {
      _backgroundRefreshList(key, box, unread, offset, limit);
      return _parseListFromCache(cached);
    }

    try {
      final ApiEnvelope<List<Notification>> envelope = await _api.list(
        unread: unread,
        offset: offset,
        limit: limit,
      );
      final List<Notification> items = envelope.data ?? <Notification>[];
      await _cache.writeMap(
        box,
        key,
        <String, dynamic>{
          'items': items.map((Notification e) => e.toJson()).toList(),
        },
      );
      return items;
    } on Object {
      if (cached != null) return _parseListFromCache(cached);
      rethrow;
    }
  }

  @override
  Future<UnreadCount> getUnreadCount() async {
    final ApiEnvelope<UnreadCount> envelope = await _api.getUnreadCount();
    return envelope.data!;
  }

  @override
  Future<Notification> markRead(String id) async {
    final ApiEnvelope<Notification> envelope = await _api.markRead(id);
    await _invalidateAllCaches();
    return envelope.data!;
  }

  @override
  Future<void> markAllRead() async {
    await _api.markAllRead();
    await _invalidateAllCaches();
  }

  @override
  Future<void> delete(String id) async {
    await _api.delete(id);
    await _invalidateAllCaches();
  }

  Future<void> _invalidateAllCaches() async {
    final Box<Map<dynamic, dynamic>> box = HiveInit.notifications;
    final List<dynamic> keys = box.keys.toList();
    await Future.wait(
      keys.map((dynamic k) => _cache.delete(box, k.toString())),
    );
  }

  void _backgroundRefreshList(
    String key,
    Box<Map<dynamic, dynamic>> box,
    bool unread,
    int offset,
    int limit,
  ) {
    _api
        .list(unread: unread, offset: offset, limit: limit)
        .then((ApiEnvelope<List<Notification>> envelope) {
      final List<Notification> items = envelope.data ?? <Notification>[];
      _cache.writeMap(
        box,
        key,
        <String, dynamic>{
          'items': items.map((Notification e) => e.toJson()).toList(),
        },
      );
    }).ignore();
  }

  List<Notification> _parseListFromCache(Map<String, dynamic> cached) {
    final dynamic rawItems = cached['items'];
    if (rawItems is List) {
      return rawItems
          .map((dynamic e) {
            try {
              return Notification.fromJson(
                (e as Map).cast<String, dynamic>(),
              );
            } on Object {
              return const Notification(
                id: '',
                type: '',
                title: '',
                createdAt: '',
              );
            }
          })
          .where((Notification item) => item.id.isNotEmpty)
          .toList();
    }
    return <Notification>[];
  }
}
