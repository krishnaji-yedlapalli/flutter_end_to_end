import 'package:app_core/core/routing/feature_route_module.dart';
import 'package:go_router/go_router.dart';

import '../automatic_keep_alive.dart';

class KeepAliveRouterModule implements FeatureRouteModule {
  const KeepAliveRouterModule();

  static const _segment = 'keepalive';

  @override
  String entryLocation(String parentPath) => '$parentPath/$_segment';

  @override
  RouteBase buildRoute(String parentPath) {
    return GoRoute(
        path: _segment,
        name: 'KeepAlive screen',
        builder: (context, state) {
          return const AutomaticKeepAliveScreen();
        });
  }
}
