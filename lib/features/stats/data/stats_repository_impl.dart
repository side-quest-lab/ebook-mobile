import 'package:hive_flutter/hive_flutter.dart';

import 'package:e_book_library/core/constants/app_constants.dart';
import 'package:e_book_library/core/network/api_envelope.dart';
import 'package:e_book_library/core/network/dio_client.dart';
import 'package:e_book_library/core/storage/hive_init.dart';
import 'package:e_book_library/features/stats/data/stats_api.dart';
import 'package:e_book_library/features/stats/domain/entities/achievement.dart';
import 'package:e_book_library/features/stats/domain/entities/reading_goal.dart';
import 'package:e_book_library/features/stats/domain/entities/reading_stat.dart';
import 'package:e_book_library/features/stats/domain/stats_repository.dart';
import 'package:e_book_library/shared/data/cache/cache_service.dart';

class StatsRepositoryImpl implements StatsRepository {
  StatsRepositoryImpl({
    required DioClient dioClient,
    required CacheService cache,
  })  : _api = StatsApi(dioClient),
        _cache = cache;

  final StatsApi _api;
  final CacheService _cache;

  static const String _achievementsKey = 'cache:achievements';
  static const String _goalsKey = 'cache:goals';
  static const List<String> _statsPeriods = <String>['week', 'month', 'year'];

  String _statsCacheKey(String period) => 'cache:stats:$period';

  @override
  Future<List<ReadingStat>> getStats({String period = 'week'}) async {
    final String key = _statsCacheKey(period);
    final Box<Map<dynamic, dynamic>> box = HiveInit.stats;

    final Map<String, dynamic>? cached = _cache.readMap(box, key);
    final DateTime? saved = _cache.savedAt(box, key);
    final bool fresh = saved != null &&
        DateTime.now().difference(saved) < AppConstants.listCacheTtl;

    if (cached != null && fresh) {
      _backgroundRefreshStats(key, box, period);
      return _parseStatsListFromCache(cached);
    }

    try {
      final ApiEnvelope<List<ReadingStat>> envelope =
          await _api.getStats(period: period);
      final List<ReadingStat> items = envelope.data ?? <ReadingStat>[];
      await _cache.writeMap(
        box,
        key,
        <String, dynamic>{
          'items': items.map((ReadingStat e) => e.toJson()).toList(),
        },
      );
      return items;
    } on Object {
      if (cached != null) return _parseStatsListFromCache(cached);
      rethrow;
    }
  }

  @override
  Future<ReadingStat> upsertStat({
    required String date,
    int? pagesRead,
    int? readingTimeMinutes,
    int? booksCompleted,
  }) async {
    final ApiEnvelope<ReadingStat> envelope = await _api.upsertStat(
      date: date,
      pagesRead: pagesRead,
      readingTimeMinutes: readingTimeMinutes,
      booksCompleted: booksCompleted,
    );
    await _invalidateStatsCache();
    return envelope.data!;
  }

  @override
  Future<List<Achievement>> getAchievements() async {
    final Box<Map<dynamic, dynamic>> box = HiveInit.achievements;

    final Map<String, dynamic>? cached = _cache.readMap(box, _achievementsKey);
    final DateTime? saved = _cache.savedAt(box, _achievementsKey);
    final bool fresh = saved != null &&
        DateTime.now().difference(saved) < AppConstants.listCacheTtl;

    if (cached != null && fresh) {
      _backgroundRefreshAchievements(box);
      return _parseAchievementsListFromCache(cached);
    }

    try {
      final ApiEnvelope<List<Achievement>> envelope =
          await _api.getAchievements();
      final List<Achievement> items = envelope.data ?? <Achievement>[];
      await _cache.writeMap(
        box,
        _achievementsKey,
        <String, dynamic>{
          'items': items.map((Achievement e) => e.toJson()).toList(),
        },
      );
      return items;
    } on Object {
      if (cached != null) return _parseAchievementsListFromCache(cached);
      rethrow;
    }
  }

  @override
  Future<List<ReadingGoal>> getGoals() async {
    final Box<Map<dynamic, dynamic>> box = HiveInit.goals;

    final Map<String, dynamic>? cached = _cache.readMap(box, _goalsKey);
    final DateTime? saved = _cache.savedAt(box, _goalsKey);
    final bool fresh = saved != null &&
        DateTime.now().difference(saved) < AppConstants.listCacheTtl;

    if (cached != null && fresh) {
      _backgroundRefreshGoals(box);
      return _parseGoalsListFromCache(cached);
    }

    try {
      final ApiEnvelope<List<ReadingGoal>> envelope = await _api.getGoals();
      final List<ReadingGoal> items = envelope.data ?? <ReadingGoal>[];
      await _cache.writeMap(
        box,
        _goalsKey,
        <String, dynamic>{
          'items': items.map((ReadingGoal e) => e.toJson()).toList(),
        },
      );
      return items;
    } on Object {
      if (cached != null) return _parseGoalsListFromCache(cached);
      rethrow;
    }
  }

  @override
  Future<ReadingGoal> createOrUpdateGoal({
    required String type,
    required int targetValue,
    required String periodStart,
    required String periodEnd,
  }) async {
    final ApiEnvelope<ReadingGoal> envelope = await _api.createOrUpdateGoal(
      type: type,
      targetValue: targetValue,
      periodStart: periodStart,
      periodEnd: periodEnd,
    );
    await _invalidateGoalsCache();
    return envelope.data!;
  }

  @override
  Future<ReadingGoal> patchGoal(
    String id, {
    String? type,
    int? targetValue,
    String? periodStart,
    String? periodEnd,
    bool? isActive,
  }) async {
    final ApiEnvelope<ReadingGoal> envelope = await _api.patchGoal(
      id,
      type: type,
      targetValue: targetValue,
      periodStart: periodStart,
      periodEnd: periodEnd,
      isActive: isActive,
    );
    await _invalidateGoalsCache();
    return envelope.data!;
  }

  @override
  Future<void> deleteGoal(String id) async {
    await _api.deleteGoal(id);
    await _invalidateGoalsCache();
  }

  Future<void> _invalidateStatsCache() async {
    final Box<Map<dynamic, dynamic>> box = HiveInit.stats;
    await Future.wait<void>(
      _statsPeriods.map(
        (String p) => _cache.delete(box, _statsCacheKey(p)),
      ),
    );
  }

  Future<void> _invalidateGoalsCache() async {
    final Box<Map<dynamic, dynamic>> box = HiveInit.goals;
    await _cache.delete(box, _goalsKey);
  }

  void _backgroundRefreshStats(
    String key,
    Box<Map<dynamic, dynamic>> box,
    String period,
  ) {
    _api.getStats(period: period).then((ApiEnvelope<List<ReadingStat>> envelope) {
      final List<ReadingStat> items = envelope.data ?? <ReadingStat>[];
      _cache.writeMap(
        box,
        key,
        <String, dynamic>{
          'items': items.map((ReadingStat e) => e.toJson()).toList(),
        },
      );
    }).ignore();
  }

  void _backgroundRefreshAchievements(Box<Map<dynamic, dynamic>> box) {
    _api.getAchievements().then((ApiEnvelope<List<Achievement>> envelope) {
      final List<Achievement> items = envelope.data ?? <Achievement>[];
      _cache.writeMap(
        box,
        _achievementsKey,
        <String, dynamic>{
          'items': items.map((Achievement e) => e.toJson()).toList(),
        },
      );
    }).ignore();
  }

  void _backgroundRefreshGoals(Box<Map<dynamic, dynamic>> box) {
    _api.getGoals().then((ApiEnvelope<List<ReadingGoal>> envelope) {
      final List<ReadingGoal> items = envelope.data ?? <ReadingGoal>[];
      _cache.writeMap(
        box,
        _goalsKey,
        <String, dynamic>{
          'items': items.map((ReadingGoal e) => e.toJson()).toList(),
        },
      );
    }).ignore();
  }

  List<ReadingStat> _parseStatsListFromCache(Map<String, dynamic> cached) {
    final dynamic rawItems = cached['items'];
    if (rawItems is List) {
      return rawItems
          .map((dynamic e) {
            try {
              return ReadingStat.fromJson(
                (e as Map).cast<String, dynamic>(),
              );
            } on Object {
              return const ReadingStat(id: '', date: '');
            }
          })
          .where((ReadingStat item) => item.id.isNotEmpty)
          .toList();
    }
    return <ReadingStat>[];
  }

  List<Achievement> _parseAchievementsListFromCache(
    Map<String, dynamic> cached,
  ) {
    final dynamic rawItems = cached['items'];
    if (rawItems is List) {
      return rawItems
          .map((dynamic e) {
            try {
              return Achievement.fromJson(
                (e as Map).cast<String, dynamic>(),
              );
            } on Object {
              return const Achievement(id: '', name: '');
            }
          })
          .where((Achievement item) => item.id.isNotEmpty)
          .toList();
    }
    return <Achievement>[];
  }

  List<ReadingGoal> _parseGoalsListFromCache(Map<String, dynamic> cached) {
    final dynamic rawItems = cached['items'];
    if (rawItems is List) {
      return rawItems
          .map((dynamic e) {
            try {
              return ReadingGoal.fromJson(
                (e as Map).cast<String, dynamic>(),
              );
            } on Object {
              return const ReadingGoal(
                id: '',
                type: '',
                targetValue: 0,
                periodStart: '',
                periodEnd: '',
              );
            }
          })
          .where((ReadingGoal item) => item.id.isNotEmpty)
          .toList();
    }
    return <ReadingGoal>[];
  }
}
