import 'package:app_core/core/data/network/network_client.dart';
import 'package:app_core/core/data/network/network_client_config.dart';
import 'package:app_core/core/data/network/network_client_factory.dart';
import 'package:app_core/core/data/network/pinning_policy.dart';
import 'package:app_core/core/data/strategy/firebase_url_strategy.dart';
import 'package:app_core/core/environment/env_config.dart';
import 'package:dio/dio.dart';

class SchoolsNetworkModule {
  static NetworkClient build({required List<Interceptor> sessionInterceptors}) =>
      NetworkClientFactory.create(NetworkClientConfig(
        baseUrl: EnvConfig.mainSessionBaseUrl,
        urlStrategy: FirebaseUrlStrategy(),
        pinningPolicy:
            PinningPolicy.certificateFingerprints(EnvConfig.mainSessionPins),
        interceptors: sessionInterceptors,
      ));
}
