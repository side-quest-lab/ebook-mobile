import 'package:hive_flutter/hive_flutter.dart';

import 'package:e_book_library/core/constants/app_constants.dart';
import 'package:e_book_library/core/network/api_envelope.dart';
import 'package:e_book_library/core/network/dio_client.dart';
import 'package:e_book_library/core/storage/hive_init.dart';
import 'package:e_book_library/features/profile/data/profile_api.dart';
import 'package:e_book_library/features/profile/domain/entities/device.dart';
import 'package:e_book_library/features/profile/domain/entities/notification_preferences.dart';
import 'package:e_book_library/features/profile/domain/entities/user_profile.dart';
import 'package:e_book_library/features/profile/domain/profile_repository.dart';
import 'package:e_book_library/shared/data/cache/cache_service.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl({
    required DioClient dioClient,
    required CacheService cache,
  })  : _api = ProfileApi(dioClient),
        _cache = cache;

  final ProfileApi _api;
  final CacheService _cache;

  static const String _cacheKey = 'cache:user:profile';

  @override
  Future<UserProfile> getProfile() async {
    final Box<Map<dynamic, dynamic>> box = HiveInit.userProfile;

    final Map<String, dynamic>? cached = _cache.readMap(box, _cacheKey);
    final DateTime? saved = _cache.savedAt(box, _cacheKey);
    final bool fresh = saved != null &&
        DateTime.now().difference(saved) < AppConstants.detailCacheTtl;

    if (cached != null && fresh) {
      _backgroundRefresh(box);
      return UserProfile.fromJson(cached);
    }

    try {
      final ApiEnvelope<UserProfile> envelope = await _api.getProfile();
      final UserProfile profile = envelope.data!;
      await _cache.writeMap(box, _cacheKey, profile.toJson());
      return profile;
    } on Object {
      if (cached != null) return UserProfile.fromJson(cached);
      rethrow;
    }
  }

  @override
  Future<UserProfile> updateProfile({
    String? firstName,
    String? lastName,
    String? bio,
    String? phone,
    List<String>? favoriteGenres,
  }) async {
    final ApiEnvelope<UserProfile> envelope = await _api.updateProfile(
      firstName: firstName,
      lastName: lastName,
      bio: bio,
      phone: phone,
      favoriteGenres: favoriteGenres,
    );
    final UserProfile profile = envelope.data!;
    final Box<Map<dynamic, dynamic>> box = HiveInit.userProfile;
    await _cache.writeMap(box, _cacheKey, profile.toJson()
        .cast<String, dynamic>());
    return profile;
  }

  void _backgroundRefresh(Box<Map<dynamic, dynamic>> box) {
    _api.getProfile().then((ApiEnvelope<UserProfile> envelope) {
      final UserProfile profile = envelope.data!;
      _cache.writeMap(box, _cacheKey, profile.toJson());
    }).ignore();
  }

  @override
  Future<Device> registerDevice({
    required String platform,
    required String token,
    required String appVersion,
  }) async {
    final ApiEnvelope<Device> envelope = await _api.registerDevice(
      platform: platform,
      token: token,
      appVersion: appVersion,
    );
    return envelope.data!;
  }

  @override
  Future<void> deleteDevice(String id) async {
    await _api.deleteDevice(id);
  }

  @override
  Future<NotificationPreferences> getNotificationPreferences() async {
    final ApiEnvelope<NotificationPreferences> envelope =
        await _api.getNotificationPreferences();
    return envelope.data!;
  }

  @override
  Future<NotificationPreferences> patchNotificationPreferences(
    Map<String, bool> preferences,
  ) async {
    final ApiEnvelope<NotificationPreferences> envelope =
        await _api.patchNotificationPreferences(preferences);
    return envelope.data!;
  }
}
