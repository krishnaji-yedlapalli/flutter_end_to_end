import 'package:app_core/core/routing/feature_route_module.dart';
import 'package:go_router/go_router.dart';

import '../localization.dart';

class LocalizationRouterModule implements FeatureRouteModule {
  const LocalizationRouterModule();

  static const _segment = 'localization';

  @override
  String entryLocation(String parentPath) => '$parentPath/$_segment';

  @override
  RouteBase buildRoute(String parentPath) {
    return GoRoute(
        path: _segment,
        name: 'Localization',
        builder: (context, state) {
          return const LocalizationDatePicker();
        });
  }
}
