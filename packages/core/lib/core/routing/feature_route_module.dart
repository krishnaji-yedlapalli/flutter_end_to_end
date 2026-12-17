import 'package:go_router/go_router.dart';

abstract interface class FeatureRouteModule {

  /// Child will have it's won handling of routing
  String entryLocation(String parentPath);

  /// Builds the feature's routes with the same mount point for redirects.
  RouteBase buildRoute(String parentPath);
}
