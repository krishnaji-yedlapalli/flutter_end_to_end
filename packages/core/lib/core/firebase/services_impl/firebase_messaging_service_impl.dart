import 'dart:async';

import 'package:app_core/core/firebase/services/firebase_messaging_service.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// Concrete implementation of [FirebaseMessagingService].
class FirebaseMessagingServiceImpl extends FirebaseMessagingService {
  FirebaseMessagingServiceImpl();

  late final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  bool _isInitialized = false;

  static Map<String, dynamic> _message(RemoteMessage message) => {
        'messageId': message.messageId,
        'title': message.notification?.title,
        'body': message.notification?.body,
        'data': message.data,
      };

  @override
  bool get isInitialized => _isInitialized;

  @override
  Future<void> initialize() async {
    if (_isInitialized) return;
    _isInitialized = true;
  }

  // Mapping the SDK streams keeps subscription ownership with the caller.
  @override
  Stream<Map<String, dynamic>> get onMessage =>
      FirebaseMessaging.onMessage.map(_message);

  @override
  Stream<Map<String, dynamic>> get onMessageOpenedApp =>
      FirebaseMessaging.onMessageOpenedApp.map(_message);

  @override
  Future<Map<String, dynamic>?> getInitialMessage() async {
    if (!_isInitialized) return null;
    final initial = await _messaging.getInitialMessage();
    return initial == null ? null : _message(initial);
  }

  @override
  Future<void> dispose() async {
    _isInitialized = false;
  }

  @override
  Future<String?> getToken() async {
    if (!_isInitialized) return null;
    return await _messaging.getToken();
  }

  @override
  Future<void> deleteToken() async {
    if (!_isInitialized) return;
    await _messaging.deleteToken();
  }

  @override
  Future<bool> requestPermission() async {
    if (!_isInitialized) return false;
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      announcement: true,
    );
    return settings.authorizationStatus == AuthorizationStatus.authorized;
  }

  @override
  Future<void> subscribeToTopic(String topic) async {
    if (!_isInitialized) return;
    await _messaging.subscribeToTopic(topic);
  }

  @override
  Future<void> unsubscribeFromTopic(String topic) async {
    if (!_isInitialized) return;
    await _messaging.unsubscribeFromTopic(topic);
  }
}
