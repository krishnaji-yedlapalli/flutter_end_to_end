import 'dart:async';

import 'package:app_core/core/firebase/services/firebase_messaging_service.dart';
import 'package:app_core/core/mixins/notifiers.dart';
import 'package:app_core/core/notifications/local_notification_service.dart';
import 'package:flutter/foundation.dart';

/// One listener for the lifetime of the host, independent of dashboard visits.
class AppNotificationListener {
  AppNotificationListener(this._messaging);

  final FirebaseMessagingService _messaging;
  final _local = LocalNotificationService();
  final _pending = <String?>[];
  final _subscriptions = <StreamSubscription<Map<String, dynamic>>>[];
  ValueChanged<String?>? _navigate;
  bool _disposed = false;

  void start() {
    if (_disposed || _subscriptions.isNotEmpty) return;
    if (!kIsWeb) {
      unawaited(_local.initialize(_opened).catchError(_report));
    }
    _subscriptions.add(_messaging.onMessage.listen(
      _foreground,
      onError: _report,
    ));
    _subscriptions.add(_messaging.onMessageOpenedApp.listen(
      (message) => _opened(_path(message)),
      onError: _report,
    ));
    unawaited(_readInitialMessage().catchError(_report));
  }

  Future<void> _readInitialMessage() async {
    final initial = await _messaging.getInitialMessage();
    if (initial != null) _opened(_path(initial));
  }

  static String? _path(Map<String, dynamic> message) {
    final data = message['data'];
    final path = data is Map ? data['path'] : null;
    return path is String ? path : null;
  }

  void _foreground(Map<String, dynamic> message) {
    final title = message['title'] as String?;
    final body = message['body'] as String?;
    if (kIsWeb) {
      Notifiers.toastNotifier(
          '${title ?? 'Title Missing'} \n ${body ?? 'No Body'}');
      return;
    }
    unawaited(_local
        .show(
          id: 0,
          title: title,
          body: body,
          payload: _path(message),
        )
        .catchError(_report));
  }

  void _opened(String? path) {
    if (_disposed) return;
    final navigate = _navigate;
    if (navigate == null) {
      _pending.add(path);
    } else {
      navigate(path);
    }
  }

  void attachRouter(ValueChanged<String?> navigate) {
    if (_disposed) return;
    _navigate = navigate;
    for (final path in _pending) {
      navigate(path);
    }
    _pending.clear();
  }

  static void _report(Object error) {
    debugPrint('Notification handling failed (${error.runtimeType})');
  }

  void dispose() {
    _disposed = true;
    _navigate = null;
    _pending.clear();
    _local.dispose();
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _subscriptions.clear();
  }
}
