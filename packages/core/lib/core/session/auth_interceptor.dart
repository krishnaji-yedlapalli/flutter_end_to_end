import 'package:app_core/core/session/token_storage.dart';
import 'package:dio/dio.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this.storage);
  final TokenStorage storage;

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (options.extra['skipAuth'] == true) return handler.next(options);
    try {
      final token = await storage.readAccessToken();
      if (token != null && token.isNotEmpty) options.headers['Authorization'] = 'Bearer $token';
    } catch (_) {
      // A failed secure-storage read leaves the request unauthenticated.
    }
    handler.next(options);
  }
}
