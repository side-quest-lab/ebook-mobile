import 'package:e_book_library/features/stats/domain/entities/achievement.dart';
import 'package:e_book_library/features/stats/domain/entities/reading_goal.dart';
import 'package:e_book_library/features/stats/domain/entities/reading_stat.dart';

abstract class StatsRepository {
  Future<List<ReadingStat>> getStats({String period});
  Future<ReadingStat> upsertStat({
    required String date,
    int? pagesRead,
    int? readingTimeMinutes,
    int? booksCompleted,
  });
  Future<List<Achievement>> getAchievements();
  Future<List<ReadingGoal>> getGoals();
  Future<ReadingGoal> createOrUpdateGoal({
    required String type,
    required int targetValue,
    required String periodStart,
    required String periodEnd,
  });
  Future<ReadingGoal> patchGoal(
    String id, {
    String? type,
    int? targetValue,
    String? periodStart,
    String? periodEnd,
    bool? isActive,
  });
  Future<void> deleteGoal(String id);
}
