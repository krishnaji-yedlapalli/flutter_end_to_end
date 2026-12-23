import 'package:app_core/core/session/session_auth_events.dart';
import 'package:app_core/core/session/token_storage.dart';
import 'package:dio/dio.dart';

/// Serializes 401 handling so queued requests reuse the refreshed token.
class TokenRefreshInterceptor extends QueuedInterceptorsWrapper {
  final TokenStorage _tokenStorage;
  final SessionAuthEvents _authEvents;
  final Dio _refreshDio;
  final String _refreshEndpoint;
  final Duration _refreshTimeout;
  bool _expirationEmitted = false;
  static const _retryKey = '_tokenRefreshRetried';

  TokenRefreshInterceptor({
    required TokenStorage tokenStorage,
    required Dio refreshDio,
    required String refreshEndpoint,
    required SessionAuthEvents authEvents,
    Duration refreshTimeout = const Duration(seconds: 10),
  }) : _tokenStorage = tokenStorage,
       _authEvents = authEvents,
       _refreshDio = refreshDio,
       _refreshEndpoint = refreshEndpoint,
       _refreshTimeout = refreshTimeout;

  Future<void> _expireSession() async {
    try {
      await _tokenStorage.deleteAll();
    } finally {
      if (!_expirationEmitted) {
        _expirationEmitted = true;
        _authEvents.emitExpired();
      }
    }
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final request = err.requestOptions;
    if (err.response?.statusCode != 401 || request.extra['skipAuth'] == true) {
      return handler.next(err);
    }
    try {
      if (request.extra[_retryKey] == true) {
        await _expireSession();
        return handler.reject(err);
      }
      var token = await _tokenStorage.readAccessToken();
      final alreadyRefreshed = token != null &&
          request.headers['Authorization'] != 'Bearer $token';
      if (!alreadyRefreshed) {
        final refreshToken = await _tokenStorage.readRefreshToken();
        if (refreshToken == null) {
          await _expireSession();
          return handler.reject(err);
        }
        try {
          final response = await _refreshDio.post<dynamic>(_refreshEndpoint,
            data: {'refresh_token': refreshToken},
            options: Options(sendTimeout: _refreshTimeout,
              receiveTimeout: _refreshTimeout));
          final data = response.data as Map;
          token = data['access_token'] as String?;
          if (token == null || token.isEmpty) throw StateError('Missing access token');
          await _tokenStorage.writeAccessToken(token);
          final renewedRefreshToken = data['refresh_token'] as String?;
          if (renewedRefreshToken != null) {
            await _tokenStorage.writeRefreshToken(renewedRefreshToken);
          }
          _expirationEmitted = false;
        } catch (_) {
          await _expireSession();
          return handler.reject(err);
        }
      }
      request.extra[_retryKey] = true;
      request.headers['Authorization'] = 'Bearer $token';
      try {
        handler.resolve(await _refreshDio.fetch<dynamic>(request));
      } on DioException catch (retryError) {
        if (retryError.response?.statusCode == 401) await _expireSession();
        handler.reject(retryError);
      }
    } catch (_) {
      // Storage failures must still complete the request's interceptor handler.
      handler.reject(err);
    }
  }
}
