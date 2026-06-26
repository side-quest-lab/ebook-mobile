import 'package:e_book_library/core/constants/api_constants.dart';
import 'package:e_book_library/core/network/api_envelope.dart';
import 'package:e_book_library/core/network/dio_client.dart';
import 'package:e_book_library/features/profile/domain/entities/device.dart';
import 'package:e_book_library/features/profile/domain/entities/notification_preferences.dart';
import 'package:e_book_library/features/profile/domain/entities/user_profile.dart';

class ProfileApi {
  ProfileApi(this._dio);

  final DioClient _dio;

  Future<ApiEnvelope<UserProfile>> getProfile() {
    return _dio.send<UserProfile>(
      () => _dio.raw.get<dynamic>(ApiConstants.userProfile),
      parseData: (dynamic raw) =>
          UserProfile.fromJson((raw as Map).cast<String, dynamic>()),
    );
  }

  Future<ApiEnvelope<UserProfile>> updateProfile({
    String? firstName,
    String? lastName,
    String? bio,
    String? phone,
    List<String>? favoriteGenres,
  }) {
    final Map<String, dynamic> body = <String, dynamic>{};
    if (firstName != null) body['firstName'] = firstName;
    if (lastName != null) body['lastName'] = lastName;
    if (bio != null) body['bio'] = bio;
    if (phone != null) body['phone'] = phone;
    if (favoriteGenres != null) {
      body['favoriteGenres'] = favoriteGenres;
    }
    return _dio.send<UserProfile>(
      () => _dio.raw.patch<dynamic>(
        ApiConstants.userProfile,
        data: body,
      ),
      parseData: (dynamic raw) =>
          UserProfile.fromJson((raw as Map).cast<String, dynamic>()),
    );
  }

  Future<ApiEnvelope<Device>> registerDevice({
    required String platform,
    required String token,
    required String appVersion,
  }) {
    return _dio.send<Device>(
      () => _dio.raw.post<dynamic>(
        ApiConstants.userDevices,
        data: <String, dynamic>{
          'platform': platform,
          'token': token,
          'appVersion': appVersion,
        },
      ),
      parseData: (dynamic raw) =>
          Device.fromJson((raw as Map).cast<String, dynamic>()),
    );
  }

  Future<ApiEnvelope<void>> deleteDevice(String id) {
    return _dio.send<void>(
      () => _dio.raw.delete<dynamic>(ApiConstants.userDeviceById(id)),
      parseData: (_) {},
    );
  }

  Future<ApiEnvelope<NotificationPreferences>> getNotificationPreferences() {
    return _dio.send<NotificationPreferences>(
      () => _dio.raw.get<dynamic>(ApiConstants.notificationPreferences),
      parseData: (dynamic raw) =>
          NotificationPreferences.fromJson((raw as Map).cast<String, dynamic>()),
    );
  }

  Future<ApiEnvelope<NotificationPreferences>> patchNotificationPreferences(
    Map<String, bool> preferences,
  ) {
    return _dio.send<NotificationPreferences>(
      () => _dio.raw.patch<dynamic>(
        ApiConstants.notificationPreferences,
        data: <String, dynamic>{'preferences': preferences},
      ),
      parseData: (dynamic raw) =>
          NotificationPreferences.fromJson((raw as Map).cast<String, dynamic>()),
    );
  }
}
