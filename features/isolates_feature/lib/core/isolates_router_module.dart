import 'package:app_core/core/routing/feature_route_module.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../isolate_home.dart';
import '../isolate_with_compute.dart';
import '../presentation/cubit/isolate_cubit.dart';

class IsolatesRouterModule implements FeatureRouteModule {
  const IsolatesRouterModule();

  static const _segment = 'isolates';

  @override
  String entryLocation(String parentPath) => '$parentPath/$_segment';

  @override
  RouteBase buildRoute(String parentPath) {
    return GoRoute(
        path: _segment,
        name: 'Isolates',
        builder: (context, state) {
          return const IsolateHome();
        },
        routes: [
          GoRoute(
              path: 'isolateWithWithOutLag',
              name: 'Isolates With without Lag',
              builder: (context, state) {
                try {
                  return BlocProvider(
                    create: (context) => GetIt.instance<IsolateCubit>(),
                    child: const EnhancedIsolateDemo(),
                  );
                } catch (e) {
                  // Fallback if dependencies not initialized
                  return const IsolateHome();
                }
              }),
        ]);
  }
}
