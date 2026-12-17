import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class LocalNotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _initialization;
  ValueChanged<String?>? _onOpened;

  Future<void> initialize(ValueChanged<String?> onOpened) {
    _onOpened = onOpened;
    return _initialization ??= _initialize();
  }

  Future<void> _initialize() async {
    const darwin = DarwinInitializationSettings();
    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('dash_desktop'),
        iOS: darwin,
        macOS: darwin,
      ),
      onDidReceiveNotificationResponse: (response) =>
          _onOpened?.call(response.payload),
    );
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp == true) {
      _onOpened?.call(launch?.notificationResponse?.payload);
    }
  }

  Future<void> show({
    required int id,
    String? title,
    String? body,
    String? payload,
  }) async {
    await _initialization;
    if (_onOpened == null) return;
    await _plugin.show(
      id,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails('channelId', 'channelName',
            importance: Importance.max),
        iOS: DarwinNotificationDetails(),
        macOS: DarwinNotificationDetails(),
      ),
      payload: payload,
    );
  }

  void dispose() {
    _onOpened = null;
  }
}
