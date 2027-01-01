import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/data/network/app_failure_mapper.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('HTTP statuses preserve kind and offline fallback signal', () {
    const cases = <int, (AppFailureKind, bool)>{
      400: (AppFailureKind.validationError, false),
      401: (AppFailureKind.unauthorized, false),
      403: (AppFailureKind.forbidden, false),
      404: (AppFailureKind.notFound, false),
      408: (AppFailureKind.timeout, true),
      409: (AppFailureKind.conflict, false),
      422: (AppFailureKind.validationError, false),
      429: (AppFailureKind.rateLimited, false),
      500: (AppFailureKind.serverError, true),
      502: (AppFailureKind.serviceUnavailable, true),
      503: (AppFailureKind.serviceUnavailable, true),
      504: (AppFailureKind.serviceUnavailable, true),
    };
    for (final entry in cases.entries) {
      final failure = mapStatusCodeToAppFailure(entry.key);
      expect(failure.kind, entry.value.$1, reason: '${entry.key}');
      expect(failure.isRemoteUnavailable, entry.value.$2,
          reason: '${entry.key}');
      expect(failure.statusCode, entry.key);
    }
  });

  test('Dio connection and cancellation retain distinct meaning', () {
    final request = RequestOptions(path: '/');
    final disconnected = mapDioExceptionToAppFailure(DioException(
        requestOptions: request, type: DioExceptionType.connectionError));
    final cancelled = mapDioExceptionToAppFailure(
        DioException(requestOptions: request, type: DioExceptionType.cancel));
    expect(disconnected.kind, AppFailureKind.noInternet);
    expect(disconnected.isRemoteUnavailable, isTrue);
    expect(cancelled.kind, AppFailureKind.cancelled);
    expect(cancelled.isCancellation, isTrue);
    expect(cancelled.isRemoteUnavailable, isFalse);
  });

  test('StateError maps to staleState', () {
    final failure = appFailureFrom(StateError('Bad state: No element'));
    expect(failure.kind, AppFailureKind.staleState);
    expect(failure.messageKey, 'error.staleState');
  });

  test('AppFailure passed through unchanged', () {
    const original =
        AppFailure(kind: AppFailureKind.conflict, messageKey: 'error.conflict');
    expect(appFailureFrom(original), same(original));
  });
}
