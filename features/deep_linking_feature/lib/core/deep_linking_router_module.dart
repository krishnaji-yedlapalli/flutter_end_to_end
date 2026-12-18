import 'package:app_core/core/routing/feature_route_module.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../deep_linking.dart';

class DeepLinkingRouterModule implements FeatureRouteModule {
  const DeepLinkingRouterModule();

  static const _segment = 'deep-linking';

  @override
  String entryLocation(String parentPath) => '$parentPath/$_segment';

  @override
  RouteBase buildRoute(String parentPath) {
    return GoRoute(
      path: _segment,
      name: 'deeplinking',
      builder: (BuildContext context, GoRouterState state) {
        return DeepLinkingTesting();
      },
    );
  }
}
