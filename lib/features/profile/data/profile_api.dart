import 'package:e_book_library/core/constants/api_constants.dart';
import 'package:e_book_library/core/network/api_envelope.dart';
import 'package:e_book_library/core/network/dio_client.dart';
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
    if (firstName != null) body['first_name'] = firstName;
    if (lastName != null) body['last_name'] = lastName;
    if (bio != null) body['bio'] = bio;
    if (phone != null) body['phone'] = phone;
    if (favoriteGenres != null) {
      body['favorite_genres'] = favoriteGenres.join(',');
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
}
