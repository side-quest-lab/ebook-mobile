import 'package:e_book_library/core/constants/api_constants.dart';
import 'package:e_book_library/core/network/api_envelope.dart';
import 'package:e_book_library/core/network/dio_client.dart';
import 'package:e_book_library/features/stats/domain/entities/achievement.dart';
import 'package:e_book_library/features/stats/domain/entities/reading_goal.dart';
import 'package:e_book_library/features/stats/domain/entities/reading_stat.dart';

class StatsApi {
  StatsApi(this._dio);

  final DioClient _dio;

  Future<ApiEnvelope<List<ReadingStat>>> getStats({String period = 'week'}) {
    return _dio.send<List<ReadingStat>>(
      () => _dio.raw.get<dynamic>(
        ApiConstants.readingStats,
        queryParameters: <String, dynamic>{'period': period},
      ),
      parseData: (dynamic raw) {
        if (raw is List) {
          return raw
              .map((dynamic e) =>
                  ReadingStat.fromJson((e as Map).cast<String, dynamic>()))
              .toList();
        }
        return <ReadingStat>[];
      },
    );
  }

  Future<ApiEnvelope<ReadingStat>> upsertStat({
    required String date,
    int? pagesRead,
    int? readingTimeMinutes,
    int? booksCompleted,
  }) {
    final Map<String, dynamic> body = <String, dynamic>{'date': date};
    if (pagesRead != null) body['pagesRead'] = pagesRead;
    if (readingTimeMinutes != null) body['readingTimeMinutes'] = readingTimeMinutes;
    if (booksCompleted != null) body['booksCompleted'] = booksCompleted;
    return _dio.send<ReadingStat>(
      () => _dio.raw.post<dynamic>(ApiConstants.readingStats, data: body),
      parseData: (dynamic raw) =>
          ReadingStat.fromJson((raw as Map).cast<String, dynamic>()),
    );
  }

  Future<ApiEnvelope<List<Achievement>>> getAchievements() {
    return _dio.send<List<Achievement>>(
      () => _dio.raw.get<dynamic>(ApiConstants.achievements),
      parseData: (dynamic raw) {
        if (raw is List) {
          return raw
              .map((dynamic e) =>
                  Achievement.fromJson((e as Map).cast<String, dynamic>()))
              .toList();
        }
        return <Achievement>[];
      },
    );
  }

  Future<ApiEnvelope<List<ReadingGoal>>> getGoals() {
    return _dio.send<List<ReadingGoal>>(
      () => _dio.raw.get<dynamic>(ApiConstants.goals),
      parseData: (dynamic raw) {
        if (raw is List) {
          return raw
              .map((dynamic e) =>
                  ReadingGoal.fromJson((e as Map).cast<String, dynamic>()))
              .toList();
        }
        return <ReadingGoal>[];
      },
    );
  }

  Future<ApiEnvelope<ReadingGoal>> createOrUpdateGoal({
    required String type,
    required int targetValue,
    required String periodStart,
    required String periodEnd,
  }) {
    return _dio.send<ReadingGoal>(
      () => _dio.raw.post<dynamic>(
        ApiConstants.goals,
        data: <String, dynamic>{
          'type': type,
          'targetValue': targetValue,
          'periodStart': periodStart,
          'periodEnd': periodEnd,
        },
      ),
      parseData: (dynamic raw) =>
          ReadingGoal.fromJson((raw as Map).cast<String, dynamic>()),
    );
  }

  Future<ApiEnvelope<ReadingGoal>> patchGoal(
    String id, {
    String? type,
    int? targetValue,
    String? periodStart,
    String? periodEnd,
    bool? isActive,
  }) {
    final Map<String, dynamic> body = <String, dynamic>{};
    if (type != null) body['type'] = type;
    if (targetValue != null) body['targetValue'] = targetValue;
    if (periodStart != null) body['periodStart'] = periodStart;
    if (periodEnd != null) body['periodEnd'] = periodEnd;
    if (isActive != null) body['isActive'] = isActive;
    return _dio.send<ReadingGoal>(
      () => _dio.raw.patch<dynamic>(
        ApiConstants.goalById(id),
        data: body,
      ),
      parseData: (dynamic raw) =>
          ReadingGoal.fromJson((raw as Map).cast<String, dynamic>()),
    );
  }

  Future<ApiEnvelope<void>> deleteGoal(String id) {
    return _dio.send<void>(
      () => _dio.raw.delete<dynamic>(ApiConstants.goalById(id)),
      parseData: (_) {},
    );
  }
}
