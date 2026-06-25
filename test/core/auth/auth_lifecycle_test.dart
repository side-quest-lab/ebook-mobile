import 'dart:async';

import 'package:e_book_library/core/auth/auth_lifecycle.dart';
import 'package:e_book_library/core/auth/device_id_storage.dart';
import 'package:e_book_library/core/push/fcm_service.dart';
import 'package:e_book_library/features/auth/domain/entities/auth_session.dart';
import 'package:e_book_library/features/auth/domain/entities/auth_state.dart';
import 'package:e_book_library/features/auth/domain/entities/membership_tier.dart';
import 'package:e_book_library/features/auth/domain/entities/user.dart';
import 'package:e_book_library/features/profile/domain/entities/device.dart';
import 'package:e_book_library/features/profile/domain/profile_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _FakeFcmService implements FcmService {
  _FakeFcmService({String? initialToken}) : _token = initialToken;

  String? _token;
  final StreamController<String> _tokenRefreshController =
      StreamController<String>.broadcast();

  int getTokenCalls = 0;
  bool _isReady = true;

  void setToken(String? value) {
    _token = value;
  }

  void emitTokenRefresh(String token) {
    _tokenRefreshController.add(token);
  }

  @override
  Future<void> initialize() async {
    _isReady = true;
  }

  @override
  Future<String?> getToken() async {
    getTokenCalls++;
    return _token;
  }

  @override
  Stream<String> get onTokenRefresh => _tokenRefreshController.stream;

  @override
  Stream<Never> get onMessage => const Stream<Never>.empty();

  @override
  bool get isReady => _isReady;

  Future<void> dispose() async {
    await _tokenRefreshController.close();
  }
}

class _MockProfileRepository extends Mock implements ProfileRepository {}

class _InMemoryDeviceIdStorage implements DeviceIdStorage {
  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> save(String id) async {
    value = id;
  }

  @override
  Future<void> clear() async {
    value = null;
  }
}

void main() {
  late _FakeFcmService fcm;
  late _MockProfileRepository profileRepo;
  late _InMemoryDeviceIdStorage storage;
  late AuthLifecycle lifecycle;

  setUp(() {
    fcm = _FakeFcmService();
    profileRepo = _MockProfileRepository();
    storage = _InMemoryDeviceIdStorage();
    lifecycle = AuthLifecycle(
      fcmService: fcm,
      profileRepository: profileRepo,
      deviceIdStorage: storage,
      platform: 'android',
      appVersion: '1.0.0+1',
    );
  });

  tearDown(() async {
    await lifecycle.dispose();
    await fcm.dispose();
  });

  Authenticated authenticated(String userId) {
    return Authenticated(
      user: User(
        id: userId,
        firstName: 'Jane',
        lastName: 'Doe',
        email: 'jane@example.com',
        tier: MembershipTier.free,
      ),
      session: const AuthSession(
        accessToken: 'a',
        refreshToken: 'r',
        tokenType: 'Bearer',
        expiresIn: 300,
        refreshExpiresIn: 1200,
      ),
    );
  }

  test('registers device on login and stores id', () async {
    fcm.setToken('fcm-token-1');
    when(
      () => profileRepo.registerDevice(
        platform: any(named: 'platform'),
        token: any(named: 'token'),
        appVersion: any(named: 'appVersion'),
      ),
    ).thenAnswer(
      (_) async => const Device(id: 'device-1'),
    );

    await lifecycle.onAuthStateChanged(authenticated('u-1'));

    verify(
      () => profileRepo.registerDevice(
        platform: 'android',
        token: 'fcm-token-1',
        appVersion: '1.0.0+1',
      ),
    ).called(1);
    expect(storage.value, 'device-1');
  });

  test('deletes stored device on logout', () async {
    storage.value = 'device-stored';
    when(() => profileRepo.deleteDevice(any())).thenAnswer((_) async {});

    await lifecycle.onAuthStateChanged(const Unauthenticated());

    verify(() => profileRepo.deleteDevice('device-stored')).called(1);
    expect(storage.value, isNull);
  });

  test('does not delete when no device was registered', () async {
    await lifecycle.onAuthStateChanged(const Unauthenticated());

    verifyNever(() => profileRepo.deleteDevice(any()));
  });

  test('skips registration when FCM has no token', () async {
    fcm.setToken(null);

    await lifecycle.onAuthStateChanged(authenticated('u-1'));

    verifyNever(
      () => profileRepo.registerDevice(
        platform: any(named: 'platform'),
        token: any(named: 'token'),
        appVersion: any(named: 'appVersion'),
      ),
    );
    expect(storage.value, isNull);
  });

  test('re-registers when FCM token refreshes after login', () async {
    fcm.setToken('fcm-token-1');
    when(
      () => profileRepo.registerDevice(
        platform: any(named: 'platform'),
        token: any(named: 'token'),
        appVersion: any(named: 'appVersion'),
      ),
    ).thenAnswer((_) async => const Device(id: 'device-1'));

    await lifecycle.onAuthStateChanged(authenticated('u-1'));
    fcm.setToken('fcm-token-2');
    fcm.emitTokenRefresh('fcm-token-2');

    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    verify(
      () => profileRepo.registerDevice(
        platform: 'android',
        token: 'fcm-token-1',
        appVersion: '1.0.0+1',
      ),
    ).called(1);
    verify(
      () => profileRepo.registerDevice(
        platform: 'android',
        token: 'fcm-token-2',
        appVersion: '1.0.0+1',
      ),
    ).called(1);
  });

  test('tolerates delete failures during logout', () async {
    storage.value = 'device-stored';
    when(() => profileRepo.deleteDevice(any())).thenThrow(Exception('boom'));

    await lifecycle.onAuthStateChanged(const Unauthenticated());

    verify(() => profileRepo.deleteDevice('device-stored')).called(1);
    expect(storage.value, isNull);
  });

  test('tolerates register failures during login', () async {
    fcm.setToken('fcm-token-1');
    when(
      () => profileRepo.registerDevice(
        platform: any(named: 'platform'),
        token: any(named: 'token'),
        appVersion: any(named: 'appVersion'),
      ),
    ).thenThrow(Exception('boom'));

    await lifecycle.onAuthStateChanged(authenticated('u-1'));

    verify(
      () => profileRepo.registerDevice(
        platform: any(named: 'platform'),
        token: any(named: 'token'),
        appVersion: any(named: 'appVersion'),
      ),
    ).called(1);
    expect(storage.value, isNull);
  });
}