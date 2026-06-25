import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/app_config.dart';
import '../../../config/env.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/router/deep_link_handler.dart';
import '../../../core/storage/secure_token_store.dart';

final Provider<AppConfig> appConfigProvider = Provider<AppConfig>((Ref ref) {
  throw UnimplementedError('appConfigProvider must be overridden in main()');
});

final Provider<DeepLinkHandler> deepLinkHandlerProvider =
    Provider<DeepLinkHandler>((Ref ref) {
  throw UnimplementedError(
    'deepLinkHandlerProvider must be overridden in main()',
  );
});

final Provider<AppEnv> appEnvProvider = Provider<AppEnv>((Ref ref) {
  return ref.watch(appConfigProvider).env;
});

final Provider<SecureTokenStore> secureTokenStoreProvider =
    Provider<SecureTokenStore>((Ref ref) => SecureTokenStore());

final Provider<DioClient> dioClientProvider = Provider<DioClient>((Ref ref) {
  final AppConfig config = ref.watch(appConfigProvider);
  final SecureTokenStore store = ref.watch(secureTokenStoreProvider);
  return DioClient(config: config, tokenStore: store);
});
