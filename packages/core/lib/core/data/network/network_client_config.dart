import 'package:app_core/core/data/network/pinning_policy.dart';
import 'package:app_core/core/data/strategy/base_url_strategy.dart';
import 'package:dio/dio.dart';

class NetworkClientConfig {
  final String baseUrl;
  final BaseUrlStrategy urlStrategy;
  final PinningPolicy pinningPolicy;
  final List<Interceptor> interceptors;
  final Duration connectTimeout;
  final Duration receiveTimeout;

  const NetworkClientConfig(
      {required this.baseUrl,
      required this.urlStrategy,
      this.pinningPolicy = const PinningPolicy.none(),
      this.interceptors = const [],
      this.connectTimeout = const Duration(seconds: 30),
      this.receiveTimeout = const Duration(seconds: 30)});
}
