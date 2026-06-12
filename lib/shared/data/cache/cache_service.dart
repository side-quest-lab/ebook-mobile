import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/storage/hive_init.dart';

class CacheService {
  const CacheService();

  static const String _savedAtKey = 'savedAt';

  Future<void> writeMap(
    Box<Map<dynamic, dynamic>> box,
    String key,
    Map<String, dynamic> data,
  ) async {
    final Map<dynamic, dynamic> payload = <dynamic, dynamic>{
      _savedAtKey: DateTime.now().toIso8601String(),
      ...data,
    };
    await box.put(key, payload);
  }

  Map<String, dynamic>? readMap(Box<Map<dynamic, dynamic>> box, String key) {
    final Map<dynamic, dynamic>? raw = box.get(key);
    if (raw == null) return null;
    return raw.map(
      (dynamic k, dynamic v) => MapEntry<String, dynamic>(k.toString(), v),
    );
  }

  DateTime? savedAt(Box<Map<dynamic, dynamic>> box, String key) {
    final Map<String, dynamic>? entry = readMap(box, key);
    if (entry == null) return null;
    final String? raw = entry[_savedAtKey] as String?;
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<void> delete(Box<Map<dynamic, dynamic>> box, String key) async {
    await box.delete(key);
  }

  Future<void> clearAll() async {
    await Future.wait(<Future<void>>[
      HiveInit.books.clear(),
      HiveInit.bookDetail.clear(),
      HiveInit.categories.clear(),
      HiveInit.banners.clear(),
      HiveInit.userProfile.clear(),
      HiveInit.library.clear(),
      HiveInit.continueReading.clear(),
      HiveInit.borrowsActive.clear(),
      HiveInit.borrowsHistory.clear(),
      HiveInit.notifications.clear(),
      HiveInit.stats.clear(),
      HiveInit.achievements.clear(),
      HiveInit.goals.clear(),
      HiveInit.chapters.clear(),
      HiveInit.presigned.clear(),
    ]);
  }
}
