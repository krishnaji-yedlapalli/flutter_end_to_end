enum AppFailureKind {
  noInternet,
  timeout,
  unauthorized,
  notFound,
  validationError,
  rateLimited,
  serverError,
  serviceUnavailable,
  unknown,
  cancelled,
}

class AppFailure implements Exception {
  final AppFailureKind kind;
  final int? statusCode;
  final String messageKey;
  final Object? cause;
  final bool isCancellation;

  const AppFailure(
      {required this.kind,
      required this.messageKey,
      this.statusCode,
      this.cause,
      this.isCancellation = false});

  bool get isRemoteUnavailable => switch (kind) {
        AppFailureKind.noInternet ||
        AppFailureKind.timeout ||
        AppFailureKind.serverError ||
        AppFailureKind.serviceUnavailable =>
          true,
        _ => false,
      };

  @override
  String toString() => 'AppFailure($kind, statusCode: $statusCode)';
}
