import 'package:app_core/core/environment/environment.dart';
import 'package:app_core/core/firebase/analytics_route_observer.dart';
import 'package:app_core/core/routing/routing_exports.dart';
import 'package:app_core/core/utils/enums_type_def.dart';
import 'package:app_update_feature/core/app_update_router_module.dart';
import 'package:deep_linking_feature/core/deep_linking_router_module.dart';
import 'package:feature_discovery/feature_discovery.dart';
import 'package:feature_localization/core/localization_router_module.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:isolates_feature/core/isolates_router_module.dart';
import 'package:push_notifications/core/push_notifications_router_module.dart';
import 'package:regular_widgets/core/keep_alive_router_module.dart';
import 'package:regular_widgets/core/regular_widgets_router_module.dart';
import 'package:responsive_showcase/core/responsive_showcase_router_module.dart';
import 'package:routing_feature/core/routing_demo_router_module.dart';
import 'package:schools/core/schools_router_module.dart';
import 'package:scrolling/core/scrolling_router_module.dart';
import 'package:shortcuts_feature/core/shortcuts_router_module.dart';
import 'package:smart_control_iot/core/smart_control_router_module.dart';
import 'package:smart_control_mqtt/core/smart_control_mqtt_router_module.dart';
import 'package:ui_kit/page_not_found.dart';

import '../../features/daily_tracker_stub/daily_tracker_entry_point.dart'
    as daily_tracker;
import '../../features/dashboard/home_screen.dart';
import 'notification_destination.dart';
import 'route_constants.dart';

class Routing {
  static const String home = RouteConstants.home;

  /// The dashboard and router share the same feature modules.
  static const featureRoutes = <ScreenType, FeatureRouteModule>{
    ScreenType.dashboard: RegularWidgetsRouterModule(),
    ScreenType.school: SchoolRouterModule(),
    ScreenType.smartControl: SmartControlRouterModule(),
    ScreenType.smartControlMqtt: SmartControlMqttRouterModule(),
    ScreenType.routing: RoutingDemoRouterModule(),
    ScreenType.automaticKeepAlive: KeepAliveRouterModule(),
    ScreenType.localizationWithCalendar: LocalizationRouterModule(),
    ScreenType.adaptiveAndResponsiveWidgets: ResponsiveShowcaseRouterModule(),
    ScreenType.isolates: IsolatesRouterModule(),
    ScreenType.shortcuts: ShortcutsRouterModule(),
    ScreenType.deepLinking: DeepLinkingRouterModule(),
    ScreenType.appUpdate: AppUpdateRouterModule(),
    ScreenType.scrollTypes: ScrollingRouterModule(),
    ScreenType.pushNotifications: PushNotificationsRouterModule(),
  };

  static String homeScreenRoutePath(ScreenType type) {
    if (type == ScreenType.dailyTracker) {
      return daily_tracker.DailyTrackerRouterModule.logInPath;
    }
    return featureRoutes[type]!.entryLocation(home);
  }

  static final GoRouter router = GoRouter(
    navigatorKey: NavigationKeys.navigatorKey,
    initialLocation: Environment().configuration.initialRoute,
    observers: [AnalyticsRouteObserver()],
    routes: <RouteBase>[
      homeRoute(),
    ],
    errorBuilder: (context, state) => PageNotFound(state),
    redirect: (context, state) async {
      if (state.uri.path == '/' || state.uri.path.isEmpty) {
        return Routing.home;
      }
      return null;
    },
  );

  static void onNotificationOpened(String? path) {
    final destination = notificationDestination(router, path, home);
    if (destination == home) {
      router.go(home);
    } else {
      router.push(destination);
    }
  }

  /// Home items
  static RouteBase homeRoute() {
    return GoRoute(
        path: home,
        name: 'homescreen',
        builder: (BuildContext context, GoRouterState state) {
          return const FeatureDiscovery.withProvider(
              persistenceProvider: NoPersistenceProvider(),
              child: HomeScreen(routeFor: homeScreenRoutePath));
        },
        routes: [
          for (final module in featureRoutes.values) module.buildRoute(home),
          if (!daily_tracker.DailyTrackerRouterModule.isStub)
            daily_tracker.DailyTrackerRouterModule.dailyTrackerRoute(),
        ]);
  }
}
