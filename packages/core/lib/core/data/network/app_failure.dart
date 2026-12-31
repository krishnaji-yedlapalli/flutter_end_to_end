enum AppFailureKind {
  noInternet,
  timeout,
  unauthorized,
  forbidden,
  notFound,
  validationError,
  conflict,
  rateLimited,
  serverError,
  serviceUnavailable,
  unknown,
  cancelled,
  // Locally-cached entity expected to be found was missing (not a remote 404).
  staleState,
}

class AppFailure implements Exception {
  final AppFailureKind kind;
  final int? statusCode;
  final String messageKey;
  final Object? cause;
  final bool isCancellation;
  final Duration? retryAfter;

  const AppFailure(
      {required this.kind,
      required this.messageKey,
      this.statusCode,
      this.cause,
      this.isCancellation = false,
      this.retryAfter});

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
