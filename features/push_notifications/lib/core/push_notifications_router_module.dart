import 'package:app_core/core/routing/feature_route_module.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../firebase_push_notifications.dart';
import '../local_pushNotifications.dart';
import '../notifications.dart';

class PushNotificationsRouterModule implements FeatureRouteModule {
  const PushNotificationsRouterModule();

  static const _segment = 'push-notifications/remote-notifications';
  static const _local = 'push-notifications/local-notifications';
  static final _notificationKey = GlobalKey<NavigatorState>();

  @override
  String entryLocation(String parentPath) => '$parentPath/$_segment';

  @override
  RouteBase buildRoute(String parentPath) {
    return ShellRoute(
        navigatorKey: _notificationKey,
        builder: (context, state, child) =>
            NotificationWithRemoteAndLocal(
              child,
              remotePath: entryLocation(parentPath),
              localPath: '$parentPath/$_local',
            ),
        routes: [
          GoRoute(
            path: _segment,
            parentNavigatorKey: _notificationKey,
            builder: (context, state) => const FirebasePushNotifications(),
          ),
          GoRoute(
            path: _local,
            parentNavigatorKey: _notificationKey,
            builder: (context, state) => const LocalPushNotifications(),
          ),
        ]);
  }
}
