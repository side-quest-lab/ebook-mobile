import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

abstract class FcmService {
  Future<void> initialize();

  Future<String?> getToken();

  Stream<String> get onTokenRefresh;

  Stream<RemoteMessage> get onMessage;

  bool get isReady;
}

class FirebaseFcmService implements FcmService {
  FirebaseFcmService();

  FirebaseMessaging? _messaging;
  String? _cachedToken;
  bool _ready = false;

  @override
  bool get isReady => _ready;

  @override
  Future<void> initialize() async {
    try {
      _messaging = FirebaseMessaging.instance;
      await _messaging!.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      _ready = true;
    } on Object catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'fcm_service',
        ),
      );
      _messaging = null;
      _ready = false;
    }
  }

  @override
  Future<String?> getToken() async {
    if (_messaging == null) return null;
    final String? cached = _cachedToken;
    if (cached != null && cached.isNotEmpty) return cached;
    try {
      final String? token = await _messaging!.getToken();
      if (token != null && token.isNotEmpty) _cachedToken = token;
      return _cachedToken;
    } on Object {
      return null;
    }
  }

  @override
  Stream<String> get onTokenRefresh {
    final FirebaseMessaging? messaging = _messaging;
    if (messaging == null) return const Stream<String>.empty();
    return messaging.onTokenRefresh;
  }

  @override
  Stream<RemoteMessage> get onMessage {
    if (_messaging == null) return const Stream<RemoteMessage>.empty();
    return FirebaseMessaging.onMessage;
  }
}

class NoopFcmService implements FcmService {
  @override
  bool get isReady => false;

  @override
  Future<void> initialize() async {}

  @override
  Future<String?> getToken() async => null;

  @override
  Stream<String> get onTokenRefresh => const Stream<String>.empty();

  @override
  Stream<RemoteMessage> get onMessage => const Stream<RemoteMessage>.empty();
}