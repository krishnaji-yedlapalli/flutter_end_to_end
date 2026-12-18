import 'package:app_core/core/device/config/device_configurations.dart';
import 'package:app_core/core/utils/enums_type_def.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/mixins/mixins.dart';
import 'package:ui_kit/widgets/non_responsive_widgets/non_responsive_widgets.dart';

class RoutingDashboard extends StatelessWidget with CardWidgetsMixin {
  RoutingDashboard({Key? key}) : super(key: key);

  final List<(String, RouteType, IconData, {String? des})> screenTypes = [
    (
      'Shell Route with inner inner children',
      RouteType.shellRouting,
      Icons.route,
      des:
          "this will have one parent with inner children appbar will be same parent-child1-child2-child3"
    ),
    (
      'Indexed Stateful Shell Routing',
      RouteType.stateFullShellRoutingWithIndexed,
      Icons.route,
      des: "Nested routing will work based on the index"
    ),
    // ('Shell l', RouteType.stateFullShellRoutingWithoutIndexed, Icons.route, des : ""),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: const Text('Different types Shell of Routes'),
        appBar: AppBar(),
      ),
      body: GridView.builder(
          itemCount: screenTypes.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: DeviceConfiguration.isMobileResolution ? 2 : 6),
          itemBuilder: (_, index) {
            var screenDetails = screenTypes.elementAt(index);
            return buildHomeCardView(
                title: screenDetails.$1,
                des: screenDetails.des ?? '',
                icon: screenDetails.$3,
                callback: () => navigateToDashboard(
                    context, screenTypes.elementAt(index).$2));
          }),
    );
  }

  navigateToDashboard(BuildContext context, RouteType type) {
    String path = switch (type) {
      RouteType.shellRouting =>
        '${GoRouterState.of(context).matchedLocation}/parent',
      RouteType.stateFullShellRoutingWithIndexed =>
        '${GoRouterState.of(context).matchedLocation}/${type.name}/hi',
      RouteType.stateFullShellRoutingWithoutIndexed =>
        throw UnimplementedError(),
    };
    context.go(path);
  }
}
