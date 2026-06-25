import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:e_book_library/core/auth/auth_lifecycle.dart';
import 'package:e_book_library/core/auth/device_id_storage.dart';
import 'package:e_book_library/core/push/fcm_service.dart';
import 'package:e_book_library/features/auth/domain/entities/auth_state.dart';
import 'package:e_book_library/features/auth/presentation/providers/auth_provider.dart';
import 'package:e_book_library/features/notifications/presentation/providers/notifications_providers.dart';
import 'package:e_book_library/features/profile/domain/profile_repository.dart';
import 'package:e_book_library/features/profile/presentation/providers/profile_providers.dart';

final Provider<FcmService> fcmServiceProvider = Provider<FcmService>((Ref ref) {
  throw UnimplementedError('fcmServiceProvider must be overridden in main()');
});

final Provider<DeviceIdStorage> deviceIdStorageProvider =
    Provider<DeviceIdStorage>((Ref ref) {
  return SharedPrefsDeviceIdStorage();
});

final Provider<String> appVersionProvider = Provider<String>((Ref ref) {
  throw UnimplementedError('appVersionProvider must be overridden in main()');
});

final Provider<String> devicePlatformProvider = Provider<String>((Ref ref) {
  return defaultTargetPlatform.name;
});

final Provider<AuthLifecycle> authLifecycleProvider =
    Provider<AuthLifecycle>((Ref ref) {
  final FcmService fcm = ref.watch(fcmServiceProvider);
  final ProfileRepository repo = ref.watch(profileRepositoryProvider);
  final DeviceIdStorage storage = ref.watch(deviceIdStorageProvider);
  final String appVersion = ref.watch(appVersionProvider);
  final String platform = ref.watch(devicePlatformProvider);
  final AuthLifecycle lifecycle = AuthLifecycle(
    fcmService: fcm,
    profileRepository: repo,
    deviceIdStorage: storage,
    platform: platform,
    appVersion: appVersion,
  );
  ref.listen<AsyncValue<AuthState>>(
    authStateProvider,
    (AsyncValue<AuthState>? prev, AsyncValue<AuthState> next) {
      final AuthState? auth = next.value;
      if (auth is Authenticated) {
        unawaited(lifecycle.onAuthStateChanged(auth));
      } else if (auth is Unauthenticated || auth is AuthError) {
        unawaited(lifecycle.onAuthStateChanged(auth));
      }
    },
  );
  ref.onDispose(lifecycle.dispose);
  return lifecycle;
});

final Provider<void> fcmNotificationsBridgeProvider = Provider<void>((Ref ref) {
  final FcmService fcm = ref.watch(fcmServiceProvider);
  final StreamSubscription<RemoteMessage> sub = fcm.onMessage.listen((_) {
    ref.invalidate(unreadCountProvider);
  });
  ref.onDispose(sub.cancel);
});