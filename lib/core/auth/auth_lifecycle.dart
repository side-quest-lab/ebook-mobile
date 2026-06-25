import 'dart:async';

import 'package:e_book_library/core/auth/device_id_storage.dart';
import 'package:e_book_library/core/push/fcm_service.dart';
import 'package:e_book_library/features/auth/domain/entities/auth_state.dart';
import 'package:e_book_library/features/profile/domain/entities/device.dart';
import 'package:e_book_library/features/profile/domain/profile_repository.dart';

class AuthLifecycle {
  AuthLifecycle({
    required FcmService fcmService,
    required ProfileRepository profileRepository,
    required DeviceIdStorage deviceIdStorage,
    required this.platform,
    required this.appVersion,
  })  : _fcmService = fcmService,
        _profileRepository = profileRepository,
        _deviceIdStorage = deviceIdStorage;

  final FcmService _fcmService;
  final ProfileRepository _profileRepository;
  final DeviceIdStorage _deviceIdStorage;
  final String platform;
  final String appVersion;

  StreamSubscription<String>? _tokenRefreshSub;
  bool _registering = false;
  String? _lastRegisteredUserId;

  Future<void> onAuthStateChanged(AuthState? auth) async {
    if (auth is Authenticated) {
      await _handleLogin(auth);
    } else {
      await _handleLogout();
    }
  }

  Future<void> _handleLogin(Authenticated auth) async {
    final String userId = auth.user.id;
    _lastRegisteredUserId = userId;
    await _registerDeviceFor(userId);
    _subscribeToTokenRefresh();
  }

  Future<void> _handleLogout() async {
    await _tokenRefreshSub?.cancel();
    _tokenRefreshSub = null;
    final String? deviceId = await _deviceIdStorage.read();
    if (deviceId != null) {
      try {
        await _profileRepository.deleteDevice(deviceId);
      } on Object {
        // Best-effort: ignore delete failures during logout.
      }
      await _deviceIdStorage.clear();
    }
    _lastRegisteredUserId = null;
  }

  Future<void> _registerDeviceFor(String userId) async {
    if (_registering) return;
    _registering = true;
    try {
      final String? token = await _fcmService.getToken();
      if (token == null || token.isEmpty) return;
      if (_lastRegisteredUserId != userId) return;
      final Device device = await _profileRepository.registerDevice(
        platform: platform,
        token: token,
        appVersion: appVersion,
      );
      if (device.id.isEmpty) return;
      await _deviceIdStorage.save(device.id);
    } on Object {
      // Best-effort: swallow registration failures so login isn't blocked.
    } finally {
      _registering = false;
    }
  }

  void _subscribeToTokenRefresh() {
    _tokenRefreshSub?.cancel();
    _tokenRefreshSub = _fcmService.onTokenRefresh.listen((String _) {
      final String? userId = _lastRegisteredUserId;
      if (userId != null) {
        unawaited(_registerDeviceFor(userId));
      }
    });
  }

  Future<void> dispose() async {
    await _tokenRefreshSub?.cancel();
    _tokenRefreshSub = null;
  }
}