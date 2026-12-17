import 'package:app_core/core/routing/feature_route_module.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../scrolling.dart';

class ScrollingRouterModule implements FeatureRouteModule {
  const ScrollingRouterModule();

  static const _segment = 'scrollTypes';

  @override
  String entryLocation(String parentPath) => '$parentPath/$_segment';

  @override
  RouteBase buildRoute(String parentPath) {
    return GoRoute(
      path: _segment,
      name: 'Scroll Types',
      builder: (BuildContext context, GoRouterState state) {
        return const ScrollTypes();
      },
      routes: [
        GoRoute(
          path: 'singleChildScrollView',
          name: 'SingleChildScrollView Demo',
          builder: (BuildContext context, GoRouterState state) {
            return const SingleChildScrollViewDemo();
          },
        ),
        GoRoute(
          path: 'listView',
          name: 'ListView Demo',
          builder: (BuildContext context, GoRouterState state) {
            return const ListViewDemo();
          },
        ),
        GoRoute(
          path: 'gridView',
          name: 'GridView Demo',
          builder: (BuildContext context, GoRouterState state) {
            return const GridViewDemo();
          },
        ),
        GoRoute(
          path: 'customScrollView',
          name: 'CustomScrollView Demo',
          builder: (BuildContext context, GoRouterState state) {
            return const CustomScrollViewDemo();
          },
          routes: [
            GoRoute(
              path: 'sliverAppBar',
              name: 'SliverAppBar Demo',
              builder: (BuildContext context, GoRouterState state) {
                return const SliverAppBarDemo();
              },
            ),
            GoRoute(
              path: 'sliverList',
              name: 'SliverList Demo',
              builder: (BuildContext context, GoRouterState state) {
                return const SliverListDemo();
              },
            ),
            GoRoute(
              path: 'sliverGrid',
              name: 'SliverGrid Demo',
              builder: (BuildContext context, GoRouterState state) {
                return const SliverGridDemo();
              },
            ),
            GoRoute(
              path: 'sliverFillViewport',
              name: 'SliverFillViewport Demo',
              builder: (BuildContext context, GoRouterState state) {
                return const SliverFillViewportDemo();
              },
            ),
          ],
        ),
        GoRoute(
          path: 'nestedScrollView',
          name: 'NestedScrollView Demo',
          builder: (BuildContext context, GoRouterState state) {
            return const NestedScrollViewDemo();
          },
        ),
        GoRoute(
          path: 'pageView',
          name: 'PageView Demo',
          builder: (BuildContext context, GoRouterState state) {
            return const PageViewDemo();
          },
        ),
        GoRoute(
          path: 'listWheelScrollView',
          name: 'ListWheelScrollView Demo',
          builder: (BuildContext context, GoRouterState state) {
            return const ListWheelScrollViewDemo();
          },
        ),
        GoRoute(
          path: 'draggableScrollableSheet',
          name: 'DraggableScrollableSheet Demo',
          builder: (BuildContext context, GoRouterState state) {
            return const DraggableScrollableSheetDemo();
          },
        ),
        GoRoute(
          path: 'animatedList',
          name: 'AnimatedList Demo',
          builder: (BuildContext context, GoRouterState state) {
            return const AnimatedListDemo();
          },
        ),
        GoRoute(
          path: 'scrollbar',
          name: 'Scrollbar Demo',
          builder: (BuildContext context, GoRouterState state) {
            return const ScrollbarDemo();
          },
        ),
      ],
    );
  }
}
