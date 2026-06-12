import 'package:hive_flutter/hive_flutter.dart';

import '../constants/storage_keys.dart';

class HiveBoxes {
  HiveBoxes._();

  static Future<void> init() async {
    await Hive.initFlutter();
    await Future.wait(<Future<void>>[
      Hive.openBox<Map<dynamic, dynamic>>(StorageKeys.hiveBoxBooks),
      Hive.openBox<Map<dynamic, dynamic>>(StorageKeys.hiveBoxBookDetail),
      Hive.openBox<Map<dynamic, dynamic>>(StorageKeys.hiveBoxCategories),
      Hive.openBox<Map<dynamic, dynamic>>(StorageKeys.hiveBoxBanners),
      Hive.openBox<Map<dynamic, dynamic>>(StorageKeys.hiveBoxUserProfile),
      Hive.openBox<Map<dynamic, dynamic>>(StorageKeys.hiveBoxLibrary),
      Hive.openBox<Map<dynamic, dynamic>>(StorageKeys.hiveBoxContinueReading),
      Hive.openBox<Map<dynamic, dynamic>>(StorageKeys.hiveBoxBorrowsActive),
      Hive.openBox<Map<dynamic, dynamic>>(StorageKeys.hiveBoxBorrowsHistory),
      Hive.openBox<Map<dynamic, dynamic>>(StorageKeys.hiveBoxNotifications),
      Hive.openBox<Map<dynamic, dynamic>>(StorageKeys.hiveBoxStats),
      Hive.openBox<Map<dynamic, dynamic>>(StorageKeys.hiveBoxAchievements),
      Hive.openBox<Map<dynamic, dynamic>>(StorageKeys.hiveBoxGoals),
      Hive.openBox<Map<dynamic, dynamic>>(StorageKeys.hiveBoxChapters),
      Hive.openBox<Map<dynamic, dynamic>>(StorageKeys.hiveBoxPresigned),
      Hive.openBox<Map<dynamic, dynamic>>(StorageKeys.hiveBoxSettings),
    ]);
  }

  static Box<Map<dynamic, dynamic>> get settings =>
      Hive.box<Map<dynamic, dynamic>>(StorageKeys.hiveBoxSettings);
}
