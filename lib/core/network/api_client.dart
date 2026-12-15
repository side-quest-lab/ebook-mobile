import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

typedef Json = Map<String, Object?>;

class ApiFailure implements Exception {
  const ApiFailure(this.code, this.message, [this.fields = const {}]);

  final String code;
  final String message;
  final Json fields;
}

class ApiClient {
  ApiClient({Uri? baseUri}) : _baseUri = baseUri ?? _defaultUri();

  final Uri _baseUri;

  static Uri _defaultUri() {
    const configured = String.fromEnvironment('API_BASE_URL');
    if (configured.isNotEmpty) return Uri.parse(configured);
    return Uri.parse(
      Platform.isAndroid ? 'http://10.0.2.2:8000' : 'http://localhost:8000',
    );
  }

  Future<Object?> request(
    String path, {
    Json? body,
    String? accessToken,
  }) async {
    if (_baseUri.host.isEmpty ||
        (_baseUri.scheme != 'https' &&
            (!kDebugMode || _baseUri.scheme != 'http'))) {
      throw const ApiFailure(
        'CONFIGURATION',
        'An HTTPS library API is required.',
      );
    }

    final client = HttpClient();
    const deadline = Duration(seconds: 15);
    try {
      return await _send(client, path, body, accessToken).timeout(deadline);
    } on TimeoutException {
      throw const ApiFailure(
        'NETWORK_ERROR',
        'The request timed out. Try again.',
      );
    } on IOException {
      throw const ApiFailure(
        'NETWORK_ERROR',
        'Couldn’t connect to the library. Try again.',
      );
    } on FormatException {
      throw const ApiFailure(
        'RESPONSE_ERROR',
        'The library returned an unexpected response. Try again.',
      );
    } finally {
      client.close(force: true);
    }
  }

  Future<Object?> _send(
    HttpClient client,
    String path,
    Json? body,
    String? accessToken,
  ) async {
    final request = await client.openUrl(
      body == null ? 'GET' : 'POST',
      _baseUri.resolve(path),
    );
    request.followRedirects = false;
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    if (accessToken != null) {
      request.headers.set(
        HttpHeaders.authorizationHeader,
        'Bearer $accessToken',
      );
    }
    if (body != null) {
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(body));
    }
    final response = await request.close();
    if (response.statusCode == HttpStatus.tooManyRequests) {
      throw const ApiFailure(
        'THROTTLED',
        'Too many attempts. Wait a moment and try again.',
      );
    }
    if (response.statusCode == HttpStatus.unauthorized) {
      throw const ApiFailure('UNAUTHORIZED', 'Unauthorized');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw const ApiFailure(
        'SERVER_ERROR',
        'The library couldn’t complete your request. Try again.',
      );
    }
    final envelope = jsonDecode(await utf8.decoder.bind(response).join());
    if (envelope case {'status': {'code': final String code}}) {
      final data = envelope['data'];
      if (code == 'SUCCESS') return data;
      final status = envelope['status'] as Json;
      final message = status['message'];
      throw ApiFailure(
        code,
        message is String && message.isNotEmpty && code != 'INTERNAL_ERROR'
            ? message
            : 'The library couldn’t complete your request. Try again.',
        code == 'VALIDATION_ERROR' && data is Json ? data : const {},
      );
    }
    throw const FormatException('Missing API status');
  }
}
