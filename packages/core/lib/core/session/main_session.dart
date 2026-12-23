import 'package:app_core/core/session/auth_interceptor.dart';
import 'package:app_core/core/session/session_auth_events.dart';
import 'package:app_core/core/session/token_refresh_interceptor.dart';
import 'package:app_core/core/session/token_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class MainSession {
  MainSession._(this.tokenStorage, this.authEvents, this.authInterceptor,
    this.refreshInterceptor);
  final TokenStorage tokenStorage;
  final SessionAuthEvents authEvents;
  final AuthInterceptor authInterceptor;
  final TokenRefreshInterceptor refreshInterceptor;

  factory MainSession.create({required FlutterSecureStorage storage,
      required String baseUrl, required String refreshEndpoint}) {
    final tokens = TokenStorage(storage, namespace: 'main');
    final events = SessionAuthEvents();
    return MainSession._(tokens, events, AuthInterceptor(tokens),
      TokenRefreshInterceptor(tokenStorage: tokens,
        refreshDio: Dio(BaseOptions(baseUrl: baseUrl)),
        refreshEndpoint: refreshEndpoint, authEvents: events));
  }

  List<Interceptor> get interceptors => [authInterceptor, refreshInterceptor];
}
