import 'dart:async';

import 'package:app_core/core/firebase/services/firebase_crashlytics_service.dart';
import 'package:app_core/core/utils/connectivity_handler.dart';
import 'package:flutter/foundation.dart';

import '../abstractions/connectivity_monitor.dart';
import '../abstractions/offline_logger.dart';
import '../abstractions/platform_support.dart';
import '../abstractions/remote_unavailable.dart';

class CoreConnectivityMonitor implements ConnectivityMonitor {
  CoreConnectivityMonitor([ConnectivityHandler? handler])
      : _handler = handler ?? ConnectivityHandler();
  final ConnectivityHandler _handler;
  @override
  bool get isConnected => !_handler.isInitialized || _handler.isConnected;
  @override
  Stream<bool> get onChanged =>
      _handler.connectionChangeStatusController.stream;
}

class DefaultPlatformSupport implements OfflinePlatformSupport {
  const DefaultPlatformSupport();
  @override
  bool get isSupported =>
      !kIsWeb &&
      switch (defaultTargetPlatform) {
        TargetPlatform.android ||
        TargetPlatform.iOS ||
        TargetPlatform.macOS ||
        TargetPlatform.windows ||
        TargetPlatform.linux =>
          true,
        _ => false,
      };
}

class CrashlyticsOfflineLogger implements OfflineLogger {
  CrashlyticsOfflineLogger(this.resolver);
  final FirebaseCrashlyticsService? Function() resolver;

  @override
  void fallback(String featureId, UnavailableReason reason, Object error,
      StackTrace? stack) {
    this.error(error, stack, reason: '$featureId fallback: ${reason.name}');
  }

  @override
  void error(Object error, StackTrace? stack, {String? reason}) {
    final service = resolver();
    if (service == null || !service.isInitialized) {
      debugPrint('Offline: $reason: $error');
    } else {
      unawaited(service.recordError(error, stack, reason: reason));
    }
  }
}
