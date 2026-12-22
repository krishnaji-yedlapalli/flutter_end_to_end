import 'package:app_core/core/data/network/network_client.dart';
import 'package:app_core/core/data/network/network_client_config.dart';
import 'package:app_core/core/data/network/network_client_impl.dart';
import 'package:dio/dio.dart';

class NetworkClientFactory {
  static NetworkClient create(NetworkClientConfig config) {
    final dio = Dio(BaseOptions(
        baseUrl: config.baseUrl,
        connectTimeout: config.connectTimeout,
        receiveTimeout: config.receiveTimeout));
    config.pinningPolicy.applyTo(dio);
    dio.interceptors.addAll(config.interceptors);
    return NetworkClientImpl(dio: dio, urlStrategy: config.urlStrategy);
  }
}
