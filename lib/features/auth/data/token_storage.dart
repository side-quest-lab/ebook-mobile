import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:e_book_library/core/constants/app_constants.dart';

class TokenStorage {
  final FlutterSecureStorage _secureStorage;
  final SharedPreferences _prefs;

  const TokenStorage({
    required FlutterSecureStorage secureStorage,
    required SharedPreferences prefs,
  }) : _secureStorage = secureStorage,
       _prefs = prefs;

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _secureStorage.write(
      key: StorageKeys.accessToken,
      value: accessToken,
    );
    await _secureStorage.write(
      key: StorageKeys.refreshToken,
      value: refreshToken,
    );
  }

  Future<String?> getAccessToken() async {
    return _secureStorage.read(key: StorageKeys.accessToken);
  }

  Future<String?> getRefreshToken() async {
    return _secureStorage.read(key: StorageKeys.refreshToken);
  }

  Future<void> clearTokens() async {
    await _secureStorage.delete(key: StorageKeys.accessToken);
    await _secureStorage.delete(key: StorageKeys.refreshToken);
  }

  bool isOnboardingComplete() {
    return _prefs.getBool(StorageKeys.onboardingComplete) ?? false;
  }

  Future<void> setOnboardingComplete({required bool value}) async {
    await _prefs.setBool(StorageKeys.onboardingComplete, value);
  }

  Future<void> setUserId(String userId) async {
    await _prefs.setString(StorageKeys.userId, userId);
  }

  String? getUserId() {
    return _prefs.getString(StorageKeys.userId);
  }

  Future<void> clearUserId() async {
    await _prefs.remove(StorageKeys.userId);
  }
}
