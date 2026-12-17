import 'package:app_core/core/routing/feature_route_module.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../app_update_feature.dart';

class AppUpdateRouterModule implements FeatureRouteModule {
  const AppUpdateRouterModule();

  static const _segment = 'app-update';

  @override
  String entryLocation(String parentPath) => '$parentPath/$_segment';

  @override
  RouteBase buildRoute(String parentPath) {
    return GoRoute(
      path: _segment,
      name: 'App Update',
      builder: (context, state) {
        AppUpdateInjectionModule.registerDependencies();
        return BlocProvider(
          create: (_) => GetIt.instance<AppUpdateCubit>(),
          child: const AppUpdateDemoPage(),
        );
      },
    );
  }
}
