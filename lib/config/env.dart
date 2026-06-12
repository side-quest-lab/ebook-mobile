enum AppEnv { dev, iosDev, staging, prod }

extension AppEnvX on AppEnv {
  String get key {
    switch (this) {
      case AppEnv.dev:
        return 'dev';
      case AppEnv.iosDev:
        return 'ios-dev';
      case AppEnv.staging:
        return 'staging';
      case AppEnv.prod:
        return 'prod';
    }
  }
}

class AppEnvParser {
  AppEnvParser._();

  static AppEnv fromDartDefine(String? raw) {
    if (raw == null || raw.isEmpty) {
      return AppEnv.dev;
    }
    switch (raw) {
      case 'dev':
        return AppEnv.dev;
      case 'ios-dev':
        return AppEnv.iosDev;
      case 'staging':
        return AppEnv.staging;
      case 'prod':
        return AppEnv.prod;
      default:
        return AppEnv.dev;
    }
  }
}
