import 'remote_unavailable.dart';

abstract class OfflineLogger {
  void fallback(String featureId, UnavailableReason reason, Object error,
      StackTrace? stack);
  void error(Object error, StackTrace? stack, {String? reason});
}
