import 'package:app_core/core/routing/feature_route_module.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_control_mqtt/core/smart_control_mqtt_wrapper_page.dart';

import '../features/dashboard/presentation/smart_control_mqtt_dashboard.dart';
import '../features/on_and_off/presentation/on_and_off_view.dart';

class SmartControlMqttRouterModule implements FeatureRouteModule {
  const SmartControlMqttRouterModule();

  static final _smartControlTrackerShellNavigatorKey =
      GlobalKey<NavigatorState>();

  static get smartControlTrackerShellNavigatorKey =>
      _smartControlTrackerShellNavigatorKey;

  static const _parentPath = 'smart-control-mqtt';
  static const _dashboard = '$_parentPath/dashboard';
  static const _onAndOff = 'on-off';

  @override
  String entryLocation(String parentPath) => '$parentPath/$_dashboard';
  static String onAndOffPath(String dashboardLocation) =>
      '$dashboardLocation/$_onAndOff';

  @override
  ShellRoute buildRoute(String parentPath) {
    return ShellRoute(
      navigatorKey: _smartControlTrackerShellNavigatorKey,
      builder: (context, state, child) {
        return SmartControlMqttWrapperPage(child: child);
      },
      routes: [
        GoRoute(
            path: _dashboard,
            name: 'dashboard page mqtt',
            parentNavigatorKey: _smartControlTrackerShellNavigatorKey,
            pageBuilder: (BuildContext context, GoRouterState state) {
              return const NoTransitionPage(child: SmartControlMqttDashboard());
            },
            routes: [
              GoRoute(
                path: _onAndOff,
                parentNavigatorKey: _smartControlTrackerShellNavigatorKey,
                pageBuilder: (BuildContext context, GoRouterState state) {
                  return const NoTransitionPage(child: OnAndOffView());
                },
              )
            ]),
      ],
    );
  }
}
