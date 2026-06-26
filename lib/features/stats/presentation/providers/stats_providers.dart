import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:e_book_library/features/stats/data/stats_repository_impl.dart';
import 'package:e_book_library/features/stats/domain/entities/achievement.dart';
import 'package:e_book_library/features/stats/domain/entities/reading_goal.dart';
import 'package:e_book_library/features/stats/domain/entities/reading_stat.dart';
import 'package:e_book_library/features/stats/domain/stats_repository.dart';
import 'package:e_book_library/shared/data/api/api_providers.dart';
import 'package:e_book_library/shared/data/cache/cache_service.dart';

final Provider<StatsRepository> statsRepositoryProvider =
    Provider<StatsRepository>((Ref ref) {
  return StatsRepositoryImpl(
    dioClient: ref.watch(dioClientProvider),
    cache: const CacheService(),
  );
});

final readingStatsProvider =
    FutureProvider.family<List<ReadingStat>, String>(
  (Ref ref, String period) {
    return ref.watch(statsRepositoryProvider).getStats(period: period);
  },
);

final Provider<Future<ReadingStat> Function({
  required String date,
  int? pagesRead,
  int? readingTimeMinutes,
  int? booksCompleted,
})> upsertReadingStatProvider = Provider<
    Future<ReadingStat> Function({
      required String date,
      int? pagesRead,
      int? readingTimeMinutes,
      int? booksCompleted,
    })>((Ref ref) {
  return ({
    required String date,
    int? pagesRead,
    int? readingTimeMinutes,
    int? booksCompleted,
  }) async {
    final StatsRepository repo = ref.read(statsRepositoryProvider);
    final ReadingStat stat = await repo.upsertStat(
      date: date,
      pagesRead: pagesRead,
      readingTimeMinutes: readingTimeMinutes,
      booksCompleted: booksCompleted,
    );
    ref.invalidate(readingStatsProvider('week'));
    ref.invalidate(readingStatsProvider('month'));
    ref.invalidate(readingStatsProvider('year'));
    return stat;
  };
});

final FutureProvider<List<Achievement>> achievementsProvider =
    FutureProvider<List<Achievement>>((Ref ref) {
  return ref.watch(statsRepositoryProvider).getAchievements();
});

final FutureProvider<List<ReadingGoal>> goalsProvider =
    FutureProvider<List<ReadingGoal>>((Ref ref) {
  return ref.watch(statsRepositoryProvider).getGoals();
});

final Provider<Future<ReadingGoal> Function({
  required String type,
  required int targetValue,
  required String periodStart,
  required String periodEnd,
})> createOrUpdateGoalProvider = Provider<
    Future<ReadingGoal> Function({
      required String type,
      required int targetValue,
      required String periodStart,
      required String periodEnd,
    })>((Ref ref) {
  return ({
    required String type,
    required int targetValue,
    required String periodStart,
    required String periodEnd,
  }) async {
    final StatsRepository repo = ref.read(statsRepositoryProvider);
    final ReadingGoal goal = await repo.createOrUpdateGoal(
      type: type,
      targetValue: targetValue,
      periodStart: periodStart,
      periodEnd: periodEnd,
    );
    ref.invalidate(goalsProvider);
    return goal;
  };
});

final Provider<Future<ReadingGoal> Function(
  String, {
  String? type,
  int? targetValue,
  String? periodStart,
  String? periodEnd,
  bool? isActive,
})> patchGoalProvider = Provider<
    Future<ReadingGoal> Function(
      String, {
      String? type,
      int? targetValue,
      String? periodStart,
      String? periodEnd,
      bool? isActive,
    })>((Ref ref) {
  return (
    String id, {
    String? type,
    int? targetValue,
    String? periodStart,
    String? periodEnd,
    bool? isActive,
  }) async {
    final StatsRepository repo = ref.read(statsRepositoryProvider);
    final ReadingGoal goal = await repo.patchGoal(
      id,
      type: type,
      targetValue: targetValue,
      periodStart: periodStart,
      periodEnd: periodEnd,
      isActive: isActive,
    );
    ref.invalidate(goalsProvider);
    return goal;
  };
});

final Provider<Future<void> Function(String)> deleteGoalProvider =
    Provider<Future<void> Function(String)>((Ref ref) {
  return (String id) async {
    final StatsRepository repo = ref.read(statsRepositoryProvider);
    await repo.deleteGoal(id);
    ref.invalidate(goalsProvider);
  };
});
