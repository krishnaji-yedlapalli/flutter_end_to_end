import 'package:app_core/core/data/network/network_client.dart';
import 'package:app_core/core/data/network/network_client_config.dart';
import 'package:app_core/core/data/network/network_client_factory.dart';
import 'package:app_core/core/data/network/network_injection_module.dart';
import 'package:app_core/core/data/network/pinning_policy.dart';
import 'package:app_core/core/data/strategy/firebase_url_strategy.dart';
import 'package:app_core/core/environment/env_config.dart';
import 'package:app_core/core/session/main_session.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

void registerDefaultNetworkClient() {
  final getIt = GetIt.instance;
  final session = MainSession.create(
    storage: const FlutterSecureStorage(),
    baseUrl: EnvConfig.mainSessionBaseUrl,
    refreshEndpoint: EnvConfig.mainSessionRefreshEndpoint,
  );
  getIt.registerLazySingleton<MainSession>(() => session);
  final client = NetworkClientFactory.create(NetworkClientConfig(
    baseUrl: EnvConfig.mainSessionBaseUrl,
    urlStrategy: FirebaseUrlStrategy(),
    pinningPolicy: PinningPolicy.certificateFingerprints(EnvConfig.mainSessionPins),
    interceptors: session.interceptors,
  ));
  getIt.registerLazySingleton<NetworkClient>(() => client,
    instanceName: NetworkClientName.main);
  getIt.registerLazySingleton<NetworkClient>(() => client);
}
