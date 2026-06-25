import 'package:shared_preferences/shared_preferences.dart';

import '../constants/storage_keys.dart';

abstract class DeviceIdStorage {
  Future<String?> read();
  Future<void> save(String id);
  Future<void> clear();
}

class SharedPrefsDeviceIdStorage implements DeviceIdStorage {
  SharedPrefsDeviceIdStorage();

  static const String _key = StorageKeys.fcmDeviceId;

  @override
  Future<String?> read() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? value = prefs.getString(_key);
    if (value == null || value.isEmpty) return null;
    return value;
  }

  @override
  Future<void> save(String id) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, id);
  }

  @override
  Future<void> clear() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}