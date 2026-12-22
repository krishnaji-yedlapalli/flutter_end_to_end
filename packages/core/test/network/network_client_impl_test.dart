import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/data/network/network_client_impl.dart';
import 'package:app_core/core/data/strategy/passthrough_url_strategy.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a per-call base URL reaches the requested LAN host', () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://default.example/'));
    Uri? requested;
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      requested = options.uri;
      handler.resolve(Response<dynamic>(requestOptions: options,
          statusCode: 200, data: '1'));
    }));
    final client = NetworkClientImpl(dio: dio,
        urlStrategy: PassthroughUrlStrategy());
    final result = await client.makeRequest<dynamic>(
        baseUrl: 'http://192.168.1.9/', url: 'status');
    expect(result.isRight(), isTrue);
    expect(requested.toString(), 'http://192.168.1.9/status');
    client.dispose();
  });

  test('HTTP 400 returns a validation failure', () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://example.test/'));
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      handler.reject(DioException(requestOptions: options,
          type: DioExceptionType.badResponse,
          response: Response(requestOptions: options, statusCode: 400)));
    }));
    final client = NetworkClientImpl(dio: dio,
        urlStrategy: PassthroughUrlStrategy());
    final result = await client.makeRequest<dynamic>(url: 'bad');
    expect(result.isLeft(), isTrue);
    result.match((failure) => expect(failure.kind, AppFailureKind.validationError),
        (_) => fail('Expected validation failure'));
    client.dispose();
  });
}
