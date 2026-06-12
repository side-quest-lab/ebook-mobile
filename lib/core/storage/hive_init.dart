import 'package:hive_flutter/hive_flutter.dart';

import '../constants/storage_keys.dart';
import 'hive_boxes.dart';

class HiveInit {
  HiveInit._();

  static Future<void> bootstrap() async {
    await HiveBoxes.init();
  }

  static Box<Map<dynamic, dynamic>> box(String name) =>
      Hive.box<Map<dynamic, dynamic>>(name);

  static Box<Map<dynamic, dynamic>> get books =>
      Hive.box<Map<dynamic, dynamic>>(StorageKeys.hiveBoxBooks);

  static Box<Map<dynamic, dynamic>> get bookDetail =>
      Hive.box<Map<dynamic, dynamic>>(StorageKeys.hiveBoxBookDetail);

  static Box<Map<dynamic, dynamic>> get categories =>
      Hive.box<Map<dynamic, dynamic>>(StorageKeys.hiveBoxCategories);

  static Box<Map<dynamic, dynamic>> get banners =>
      Hive.box<Map<dynamic, dynamic>>(StorageKeys.hiveBoxBanners);

  static Box<Map<dynamic, dynamic>> get userProfile =>
      Hive.box<Map<dynamic, dynamic>>(StorageKeys.hiveBoxUserProfile);

  static Box<Map<dynamic, dynamic>> get library =>
      Hive.box<Map<dynamic, dynamic>>(StorageKeys.hiveBoxLibrary);

  static Box<Map<dynamic, dynamic>> get continueReading =>
      Hive.box<Map<dynamic, dynamic>>(StorageKeys.hiveBoxContinueReading);

  static Box<Map<dynamic, dynamic>> get borrowsActive =>
      Hive.box<Map<dynamic, dynamic>>(StorageKeys.hiveBoxBorrowsActive);

  static Box<Map<dynamic, dynamic>> get borrowsHistory =>
      Hive.box<Map<dynamic, dynamic>>(StorageKeys.hiveBoxBorrowsHistory);

  static Box<Map<dynamic, dynamic>> get notifications =>
      Hive.box<Map<dynamic, dynamic>>(StorageKeys.hiveBoxNotifications);

  static Box<Map<dynamic, dynamic>> get stats =>
      Hive.box<Map<dynamic, dynamic>>(StorageKeys.hiveBoxStats);

  static Box<Map<dynamic, dynamic>> get achievements =>
      Hive.box<Map<dynamic, dynamic>>(StorageKeys.hiveBoxAchievements);

  static Box<Map<dynamic, dynamic>> get goals =>
      Hive.box<Map<dynamic, dynamic>>(StorageKeys.hiveBoxGoals);

  static Box<Map<dynamic, dynamic>> get chapters =>
      Hive.box<Map<dynamic, dynamic>>(StorageKeys.hiveBoxChapters);

  static Box<Map<dynamic, dynamic>> get presigned =>
      Hive.box<Map<dynamic, dynamic>>(StorageKeys.hiveBoxPresigned);
}
