import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:e_book_library/features/profile/data/profile_repository_impl.dart';
import 'package:e_book_library/features/profile/domain/entities/notification_preferences.dart';
import 'package:e_book_library/features/profile/domain/entities/user_profile.dart';
import 'package:e_book_library/features/profile/domain/profile_repository.dart';
import 'package:e_book_library/shared/data/api/api_providers.dart';
import 'package:e_book_library/shared/data/cache/cache_service.dart';

final Provider<ProfileRepository> profileRepositoryProvider =
    Provider<ProfileRepository>((Ref ref) {
  return ProfileRepositoryImpl(
    dioClient: ref.watch(dioClientProvider),
    cache: const CacheService(),
  );
});

final FutureProvider<UserProfile> userProfileProvider =
    FutureProvider<UserProfile>((Ref ref) {
  return ref.watch(profileRepositoryProvider).getProfile();
});

class UpdateProfileController extends AsyncNotifier<UserProfile> {
  @override
  Future<UserProfile> build() async {
    return ref.watch(profileRepositoryProvider).getProfile();
  }

  Future<UserProfile> save({
    String? firstName,
    String? lastName,
    String? bio,
    String? phone,
    List<String>? favoriteGenres,
  }) async {
    state = const AsyncValue<UserProfile>.loading();
    final ProfileRepository repo = ref.read(profileRepositoryProvider);
    final UserProfile updated = await repo.updateProfile(
      firstName: firstName,
      lastName: lastName,
      bio: bio,
      phone: phone,
      favoriteGenres: favoriteGenres,
    );
    ref.invalidate(userProfileProvider);
    state = AsyncValue<UserProfile>.data(updated);
    return updated;
  }
}

final AsyncNotifierProvider<UpdateProfileController, UserProfile>
    updateProfileProvider =
    AsyncNotifierProvider<UpdateProfileController, UserProfile>(
  UpdateProfileController.new,
);

class NotificationPreferencesController
    extends AsyncNotifier<NotificationPreferences> {
  @override
  Future<NotificationPreferences> build() async {
    return ref.watch(profileRepositoryProvider).getNotificationPreferences();
  }

  Future<void> setEnabled(String type, bool enabled) async {
    final NotificationPreferences current = state.value ??
        await ref.read(profileRepositoryProvider).getNotificationPreferences();
    final NotificationPreferences next =
        current.withPreference(type, enabled);
    final NotificationPreferences previous = state.value ?? next;
    state = AsyncValue<NotificationPreferences>.data(next);
    try {
      await ref
          .read(profileRepositoryProvider)
          .patchNotificationPreferences(next.preferences);
    } on Object {
      state = AsyncValue<NotificationPreferences>.data(previous);
      rethrow;
    }
  }
}

final AsyncNotifierProvider<NotificationPreferencesController,
        NotificationPreferences> notificationPreferencesProvider =
    AsyncNotifierProvider<NotificationPreferencesController,
        NotificationPreferences>(NotificationPreferencesController.new);
