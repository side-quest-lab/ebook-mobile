class AppConstants {
  AppConstants._();

  static const String appName = 'e-book library';
  static const String configAssetPath = 'assets/config/app_config.json';
  static const String localConfigAssetPath =
      'assets/config/app_config.local.json';

  static const Duration requestTimeout = Duration(seconds: 20);
  static const Duration networkConnectTimeout = Duration(seconds: 10);

  static const Duration listCacheTtl = Duration(minutes: 5);
  static const Duration detailCacheTtl = Duration(minutes: 10);
  static const Duration presignedCacheSafety = Duration(seconds: 60);

  static const int defaultListLimit = 20;
}
