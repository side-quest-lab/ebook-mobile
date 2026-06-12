import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../core/constants/app_constants.dart';
import 'env.dart';

class AppConfig {
  const AppConfig({
    required this.env,
    required this.apiBaseUrl,
    required this.presignedHostAllowlist,
  });

  final AppEnv env;
  final String apiBaseUrl;
  final List<String> presignedHostAllowlist;

  static Future<AppConfig> load() async {
    const String envRaw = String.fromEnvironment('ENV');
    final AppEnv env = AppEnvParser.fromDartDefine(envRaw);

    final String json = await rootBundle.loadString(
      AppConstants.configAssetPath,
    );
    final Map<String, dynamic> map = jsonDecode(json) as Map<String, dynamic>;

    final Map<String, dynamic> localOverride = await _tryLoadLocal();
    final Map<String, dynamic> base = _blockFor(map, env.key);
    final Map<String, dynamic> merged = {
      ...base,
      if (localOverride.isNotEmpty) ...localOverride,
    };

    const String apiOverride = String.fromEnvironment('API_BASE_URL');
    final String apiBaseUrl = apiOverride.isNotEmpty
        ? apiOverride
        : (merged['apiBaseUrl'] as String);

    final List<dynamic> rawAllowlist =
        (merged['presignedHostAllowlist'] as List<dynamic>? ?? <dynamic>[])
            .cast<dynamic>();
    final List<String> allowlist = rawAllowlist
        .map((dynamic e) => e.toString())
        .toList(growable: false);

    return AppConfig(
      env: env,
      apiBaseUrl: apiBaseUrl,
      presignedHostAllowlist: allowlist,
    );
  }

  static Map<String, dynamic> _blockFor(Map<String, dynamic> map, String key) {
    final dynamic raw = map[key];
    if (raw is Map<String, dynamic>) {
      return raw;
    }
    if (raw is Map) {
      return raw.cast<String, dynamic>();
    }
    throw StateError('Missing env block "$key" in app_config.json');
  }

  static Future<Map<String, dynamic>> _tryLoadLocal() async {
    try {
      final String json = await rootBundle.loadString(
        AppConstants.localConfigAssetPath,
      );
      final dynamic decoded = jsonDecode(json);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      if (decoded is Map) {
        return decoded.cast<String, dynamic>();
      }
      return <String, dynamic>{};
    } on Object {
      return <String, dynamic>{};
    }
  }
}
