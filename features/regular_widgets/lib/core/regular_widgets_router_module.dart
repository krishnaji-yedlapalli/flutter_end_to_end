import 'package:app_core/core/device/config/device_configurations.dart';
import 'package:app_core/core/routing/feature_route_module.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../animations/custom_implicit_animation_widgets.dart';
import '../animations/explicit_animation_widgets.dart';
import '../animations/implicit_animations_widgets.dart';
import '../cards_list_view_grid.dart';
import '../cupertino_components.dart';
import '../dialogs.dart';
import '../material_components.dart';
import '../regular_widgets_dashboard.dart';
import '../selectable_text.dart';
import '../stepper_ui.dart';
import '../tables.dart';
import 'routing/regular_widget_routes.dart';

class RegularWidgetsRouterModule implements FeatureRouteModule {
  const RegularWidgetsRouterModule();

  static const _segment = 'dashboard';

  @override
  String entryLocation(String parentPath) =>
      DeviceConfiguration.isMobileResolution
          ? '$parentPath/$_segment'
          : '$parentPath/$_segment/${RegularWidgetRoutes.materialComponents}';

  @override
  RouteBase buildRoute(String parentPath) {
    List<
        ({
          String path,
          String name,
          Widget Function(BuildContext context, GoRouterState state) builder
        })> dashboardChildRouteList = [
      (
        path: RegularWidgetRoutes.materialComponents,
        name: 'Material Components',
        builder: (BuildContext context, GoRouterState state) {
          return const MaterialComponents();
        },
      ),
      (
        path: RegularWidgetRoutes.cupertinoComponents,
        name: 'Cupertino Components',
        builder: (BuildContext context, GoRouterState state) {
          return const CupertinoComponents();
        },
      ),
      (
        path: RegularWidgetRoutes.dialogs,
        name: 'Dialogs',
        builder: (BuildContext context, GoRouterState state) {
          return const Dialogs();
        },
      ),
      (
        path: RegularWidgetRoutes.implicitAnimations,
        name: 'Implicit Animations',
        builder: (BuildContext context, GoRouterState state) {
          return const ImplicitAnimationsWidgets();
        },
      ),
      (
        path: RegularWidgetRoutes.customImplicitAnimations,
        name: 'Custom Implicit Animations',
        builder: (BuildContext context, GoRouterState state) {
          return const CustomImplicitAnimationsWidgets();
        },
      ),
      (
        path: RegularWidgetRoutes.explicitAnimations,
        name: 'Explicit Animations',
        builder: (BuildContext context, GoRouterState state) {
          return const ExplicitAnimationsWidgets();
        },
      ),
      (
        path: RegularWidgetRoutes.tables,
        name: 'Tables',
        builder: (BuildContext context, GoRouterState state) {
          return const Tables();
        },
      ),
      (
        path: RegularWidgetRoutes.selectableText,
        name: 'Selectable Text',
        builder: (BuildContext context, GoRouterState state) {
          return const SelectableTextSample();
        },
      ),
      (
        path: RegularWidgetRoutes.cardLayouts,
        name: 'Card Layouts',
        builder: (BuildContext context, GoRouterState state) {
          return const CardsLayout();
        },
      ),
      (
        path: RegularWidgetRoutes.stepper,
        name: 'Stepper',
        builder: (BuildContext context, GoRouterState state) {
          return const StepperExampleApp();
        },
      ),
    ];

    if (DeviceConfiguration.isMobileResolution) {
      return GoRoute(
          path: _segment,
          name: 'Regularly used widgets',
          builder: (BuildContext context, GoRouterState state) {
            return RegularlyUsedWidgetsDashboard(
              dashboardPath: '$parentPath/$_segment',
            );
          },
          routes: dashboardChildRouteList
              .map((e) => GoRoute(
                  path: e.path,
                  name: e.name,
                  builder: (context, state) => Scaffold(
                      appBar: AppBar(title: Text(e.name)),
                      body: e.builder(context, state))))
              .toList());
    } else {
      return StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return RegularlyUsedWidgetsDashboard(
                dashboardPath: '$parentPath/$_segment',
                navigationShell: navigationShell);
          },
          branches: dashboardChildRouteList
              .map((e) => StatefulShellBranch(routes: [
                    GoRoute(
                        path: '$_segment/${e.path}',
                        name: e.name,
                        builder: e.builder)
                  ]))
              .toList());
    }
  }
}
