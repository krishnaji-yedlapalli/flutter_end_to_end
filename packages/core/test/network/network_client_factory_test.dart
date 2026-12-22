import 'package:app_core/core/data/network/network_client_config.dart';
import 'package:app_core/core/data/network/network_client_factory.dart';
import 'package:app_core/core/data/strategy/passthrough_url_strategy.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('factory keeps domain URLs and interceptors independent', () async {
    final seen = <String>[];
    Interceptor responder(String domain) => InterceptorsWrapper(onRequest: (options, handler) {
      seen.add('$domain:${options.uri.host}');
      handler.resolve(Response<dynamic>(requestOptions: options,
          statusCode: 200, data: domain));
    });
    final main = NetworkClientFactory.create(NetworkClientConfig(
      baseUrl: 'https://main.example/',
      urlStrategy: PassthroughUrlStrategy(),
      interceptors: [responder('main')],
    ));
    final tracker = NetworkClientFactory.create(NetworkClientConfig(
      baseUrl: 'https://tracker.example/',
      urlStrategy: PassthroughUrlStrategy(),
      interceptors: [responder('tracker')],
    ));
    await main.makeRequest<dynamic>(url: 'status');
    await tracker.makeRequest<dynamic>(url: 'status');
    expect(seen, ['main:main.example', 'tracker:tracker.example']);
    main.dispose();
    tracker.dispose();
  });
}
