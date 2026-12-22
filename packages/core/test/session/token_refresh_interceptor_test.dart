import 'package:app_core/core/session/auth_interceptor.dart';
import 'package:app_core/core/session/session_auth_events.dart';
import 'package:app_core/core/session/token_refresh_interceptor.dart';
import 'package:app_core/core/session/token_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('concurrent 401s reuse one refreshed token', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final tokens = TokenStorage(const FlutterSecureStorage(), namespace: 'main');
    await tokens.writeAccessToken('expired');
    await tokens.writeRefreshToken('refresh');
    var refreshCalls = 0;
    final refresh = Dio(BaseOptions(baseUrl: 'https://main.example/'));
    refresh.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      if (options.path == '/auth/refresh') {
        refreshCalls++;
        handler.resolve(Response(requestOptions: options, statusCode: 200,
            data: {'access_token': 'renewed'}));
      } else {
        handler.resolve(Response(requestOptions: options, statusCode: 200,
            data: options.headers['Authorization']));
      }
    }));
    final events = SessionAuthEvents();
    final dio = Dio(BaseOptions(baseUrl: 'https://main.example/'));
    dio.interceptors.addAll([
      AuthInterceptor(tokens),
      InterceptorsWrapper(onRequest: (options, handler) {
        handler.reject(DioException(requestOptions: options,
            type: DioExceptionType.badResponse,
            response: Response(requestOptions: options, statusCode: 401)), true);
      }),
      TokenRefreshInterceptor(tokenStorage: tokens, refreshDio: refresh,
          refreshEndpoint: '/auth/refresh', authEvents: events),
    ]);
    final responses = await Future.wait([
      dio.get<dynamic>('first'), dio.get<dynamic>('second'),
    ]);
    expect(refreshCalls, 1);
    expect(responses.map((response) => response.data),
        ['Bearer renewed', 'Bearer renewed']);
    dio.close();
    refresh.close();
    await events.dispose();
  });
}
