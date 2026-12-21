import 'package:app_core/analytics_exception_handler/typed_error.dart';
import 'package:app_core/core/data/utils/service_enums_typedef.dart';

enum UnavailableReason { noConnection, timeout, serverError }

class RemoteUnavailable implements Exception, TypedError {
  const RemoteUnavailable(this.reason, {this.message, this.cause});

  final UnavailableReason reason;
  final String? message;
  final Object? cause;

  @override
  DataErrorStateType get errorType => switch (reason) {
        UnavailableReason.noConnection => DataErrorStateType.noInternet,
        UnavailableReason.timeout => DataErrorStateType.timeoutException,
        UnavailableReason.serverError => DataErrorStateType.serverNotFound,
      };

  @override
  String? get errorMessage => message;

  @override
  String toString() => 'RemoteUnavailable($reason, $message)';
}
