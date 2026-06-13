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
}
