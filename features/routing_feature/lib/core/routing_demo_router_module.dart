import 'package:app_core/core/routing/feature_route_module.dart';
import 'package:app_core/core/utils/enums_type_def.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../route_dashboard.dart';
import '../shell_route/shell_child_one/shell_child_one.dart';
import '../shell_route/shell_child_one/shell_child_three.dart';
import '../shell_route/shell_child_one/shell_child_two.dart';
import '../shell_route/shell_child_one/shell_parent.dart';
import '../shell_route/shell_routing.dart';
import '../state_ful_shell_routing_with_indexed.dart';
import '../stateful_shell_routing_without_indexed.dart';

class RoutingDemoRouterModule implements FeatureRouteModule {
  const RoutingDemoRouterModule();

  static const _segment = 'route';
  static final shellNavigatorKey = GlobalKey<NavigatorState>();

  @override
  String entryLocation(String parentPath) => '$parentPath/$_segment';

  @override
  RouteBase buildRoute(String parentPath) {
    return GoRoute(
        path: _segment,
        builder: (BuildContext context, GoRouterState state) {
          return RoutingDashboard();
        },
        routes: [
          ShellRoute(
              navigatorKey: shellNavigatorKey,
              builder: (context, state, child) => ShellRouting(child),
              routes: [
                GoRoute(
                    path: 'parent',
                    parentNavigatorKey: shellNavigatorKey,
                    builder: (context, state) => const ShellChildOne(),
                    routes: [
                      GoRoute(
                          path: 'child1',
                          parentNavigatorKey: shellNavigatorKey,
                          builder: (context, state) =>
                              const ShellChildOneChildOne(),
                          routes: [
                            GoRoute(
                                path: 'child2',
                                parentNavigatorKey: shellNavigatorKey,
                                builder: (context, state) =>
                                    const ShellChildOneChildTwo(),
                                routes: [
                                  GoRoute(
                                      path: 'child3',
                                      parentNavigatorKey: shellNavigatorKey,
                                      builder: (context, state) =>
                                          const ShellChildOneChildThree())
                                ])
                          ])
                    ]),
              ]),
          StatefulShellRoute.indexedStack(
              builder: (context, state, navigationShell) =>
                  StateFulShellRoutingWithIndexed(
                      navigationShell: navigationShell),
              branches: [
                StatefulShellBranch(routes: [
                  GoRoute(
                    path:
                        '${RouteType.stateFullShellRoutingWithIndexed.name}/hi',
                    builder: (context, state) => const Text('Hi'),
                  ),
                ]),
                StatefulShellBranch(routes: [
                  GoRoute(
                      path:
                          '${RouteType.stateFullShellRoutingWithIndexed.name}/hello',
                      builder: (context, state) => const Text('Heloo'))
                ]),
                StatefulShellBranch(routes: [
                  GoRoute(
                      path:
                          '${RouteType.stateFullShellRoutingWithIndexed.name}/hola',
                      builder: (context, state) => const Text('Hola'))
                ]),
              ]),
          GoRoute(
              path: RouteType.stateFullShellRoutingWithoutIndexed.name,
              builder: (BuildContext context, GoRouterState state) =>
                  const StateFulShellRoutingWithoutIndexed())
        ]);
  }
}
