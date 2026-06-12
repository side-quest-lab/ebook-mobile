import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/storage_keys.dart';

class SecureTokenStore {
  SecureTokenStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  Future<String?> readAccessToken() =>
      _storage.read(key: StorageKeys.accessToken);

  Future<String?> readRefreshToken() =>
      _storage.read(key: StorageKeys.refreshToken);

  Future<DateTime?> readAccessExpiresAt() async {
    final String? raw = await _storage.read(key: StorageKeys.accessExpiresAt);
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  Future<DateTime?> readRefreshExpiresAt() async {
    final String? raw = await _storage.read(key: StorageKeys.refreshExpiresAt);
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> writeTokens({
    required String accessToken,
    required int accessExpiresIn,
    required String refreshToken,
    required int refreshExpiresIn,
  }) async {
    final DateTime now = DateTime.now();
    await _storage.write(key: StorageKeys.accessToken, value: accessToken);
    await _storage.write(key: StorageKeys.refreshToken, value: refreshToken);
    await _storage.write(
      key: StorageKeys.accessExpiresAt,
      value: now.add(Duration(seconds: accessExpiresIn)).toIso8601String(),
    );
    await _storage.write(
      key: StorageKeys.refreshExpiresAt,
      value: now.add(Duration(seconds: refreshExpiresIn)).toIso8601String(),
    );
  }

  Future<void> clear() async {
    await _storage.delete(key: StorageKeys.accessToken);
    await _storage.delete(key: StorageKeys.refreshToken);
    await _storage.delete(key: StorageKeys.accessExpiresAt);
    await _storage.delete(key: StorageKeys.refreshExpiresAt);
  }

  Future<bool> hasRefreshToken() async {
    final String? token = await readRefreshToken();
    return token != null && token.isNotEmpty;
  }
}
