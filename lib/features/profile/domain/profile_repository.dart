import 'package:e_book_library/features/profile/domain/entities/device.dart';
import 'package:e_book_library/features/profile/domain/entities/notification_preferences.dart';
import 'package:e_book_library/features/profile/domain/entities/user_profile.dart';

abstract class ProfileRepository {
  Future<UserProfile> getProfile();

  Future<UserProfile> updateProfile({
    String? firstName,
    String? lastName,
    String? bio,
    String? phone,
    List<String>? favoriteGenres,
  });

  Future<Device> registerDevice({
    required String platform,
    required String token,
    required String appVersion,
  });

  Future<void> deleteDevice(String id);

  Future<NotificationPreferences> getNotificationPreferences();

  Future<NotificationPreferences> patchNotificationPreferences(
    Map<String, bool> preferences,
  );
}
