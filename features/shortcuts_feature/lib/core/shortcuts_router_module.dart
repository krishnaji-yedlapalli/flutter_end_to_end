import 'package:app_core/core/routing/feature_route_module.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../shortcuts_main.dart';

class ShortcutsRouterModule implements FeatureRouteModule {
  const ShortcutsRouterModule();

  static const _segment = 'actionShortcuts';

  @override
  String entryLocation(String parentPath) => '$parentPath/$_segment';

  @override
  RouteBase buildRoute(String parentPath) {
    return GoRoute(
      path: _segment,
      name: 'Action shortcuts',
      builder: (BuildContext context, GoRouterState state) {
        return const ShortcutsTabView();
      },
    );
  }
}
