import 'package:app_core/analytics_exception_handler/typed_error.dart';
import 'package:app_core/core/data/utils/service_enums_typedef.dart';

class OfflineUnavailableException implements Exception, TypedError {
  const OfflineUnavailableException([this.message]);

  final String? message;

  @override
  DataErrorStateType get errorType => DataErrorStateType.offlineError;

  @override
  String? get errorMessage => message;

  @override
  String toString() => 'OfflineUnavailableException($message)';
}
