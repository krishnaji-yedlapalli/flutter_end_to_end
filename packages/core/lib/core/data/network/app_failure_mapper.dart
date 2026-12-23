import 'package:app_core/analytics_exception_handler/error_reporting.dart';
import 'package:app_core/core/data/network/app_failure.dart';
import 'package:dio/dio.dart';

AppFailure mapStatusCodeToAppFailure(int statusCode, {Object? cause}) {
  final kind = switch (statusCode) {
    400 => AppFailureKind.validationError,
    401 || 403 => AppFailureKind.unauthorized,
    404 => AppFailureKind.notFound,
    408 => AppFailureKind.timeout,
    429 => AppFailureKind.rateLimited,
    500 => AppFailureKind.serverError,
    502 || 503 || 504 => AppFailureKind.serviceUnavailable,
    _ => AppFailureKind.unknown,
  };
  if (kind == AppFailureKind.unknown) {
    ReportError.errorLog(cause ?? 'Unhandled HTTP status $statusCode');
  }
  return AppFailure(
      kind: kind,
      statusCode: statusCode,
      messageKey: 'error.${kind.name}',
      cause: cause);
}

AppFailure mapDioExceptionToAppFailure(DioException error) {
  if (error.type == DioExceptionType.badResponse &&
      error.response?.statusCode != null) {
    return mapStatusCodeToAppFailure(error.response!.statusCode!, cause: error);
  }
  final kind = switch (error.type) {
    DioExceptionType.cancel => AppFailureKind.cancelled,
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout =>
      AppFailureKind.timeout,
    DioExceptionType.connectionError => AppFailureKind.noInternet,
    _ => AppFailureKind.unknown,
  };
  if (kind == AppFailureKind.unknown) {
    ReportError.errorLog(error, error.stackTrace);
  }
  return AppFailure(
      kind: kind,
      messageKey: 'error.${kind.name}',
      cause: error,
      isCancellation: kind == AppFailureKind.cancelled);
}

AppFailure appFailureFrom(Object error) {
  if (error is AppFailure) return error;
  if (error is DioException) return mapDioExceptionToAppFailure(error);
  ReportError.errorLog(error);
  return AppFailure(kind: AppFailureKind.unknown,
    messageKey: 'error.unknown', cause: error);
}
