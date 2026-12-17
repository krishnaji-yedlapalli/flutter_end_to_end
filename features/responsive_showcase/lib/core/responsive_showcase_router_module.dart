import 'package:app_core/core/routing/feature_route_module.dart';
import 'package:go_router/go_router.dart';

import '../pages/responsive_showcase_page.dart';

class ResponsiveShowcaseRouterModule implements FeatureRouteModule {
  const ResponsiveShowcaseRouterModule();

  static const _segment = 'adaptive-responsive';

  @override
  String entryLocation(String parentPath) => '$parentPath/$_segment';

  @override
  RouteBase buildRoute(String parentPath) {
    return GoRoute(
        path: _segment,
        name: 'AdaptiveAndResponsive',
        builder: (context, state) {
          return const ResponsiveShowcasePage();
        });
  }
}
