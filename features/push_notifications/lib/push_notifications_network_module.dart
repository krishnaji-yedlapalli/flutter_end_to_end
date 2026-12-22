import 'package:app_core/core/data/network/network_client.dart';
import 'package:app_core/core/data/network/network_client_config.dart';
import 'package:app_core/core/data/network/network_client_factory.dart';
import 'package:app_core/core/data/strategy/passthrough_url_strategy.dart';

class PushNotificationsNetworkModule {
  static NetworkClient build() => NetworkClientFactory.create(
    NetworkClientConfig(baseUrl: 'https://fcm.googleapis.com/',
      urlStrategy: PassthroughUrlStrategy()));
}
