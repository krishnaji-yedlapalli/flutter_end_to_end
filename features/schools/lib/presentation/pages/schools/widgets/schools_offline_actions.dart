import 'package:app_offline/app_offline.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:schools/shared/models/school_view_model.dart';
import 'package:ui_kit/presentation/screens/db_configurations_for_devs.dart';
import 'package:ui_kit/presentation/screens/dumping_status.dart';
import 'package:ui_kit/presentation/widgets/offline/offline_sync_button.dart';

class SchoolsOfflineActions extends StatelessWidget {
  const SchoolsOfflineActions({super.key});
  OfflineManager get manager => GetIt.I<OfflineManager>();

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 10,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('Registered Schools:',
              style: Theme.of(context).textTheme.titleMedium),
          if (manager.isSupported) ...[
            OfflineSyncButton(manager: manager),
            ElevatedButton(
                onPressed: manager.canDump('schools')
                    ? () {
                        manager.dump('schools');
                        showDialog<void>(
                            context: context,
                            builder: (_) => DumpingStatusView(
                                manager: manager, featureId: 'schools'));
                      }
                    : null,
                child: const Text('Dump Offline Data')),
            ElevatedButton(
                onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => DbConfigurationDialog(manager: manager)),
                child: const Text('Offline Settings')),
            ElevatedButton.icon(
                onPressed: () => manager.reset('schools'),
                icon: const Icon(Icons.refresh),
                label: const Text('Reset Schools')),
          ],
        ],
      );

  void onTapOfSchool(BuildContext context, SchoolViewModel school) {
    context.go(
        Uri(
          path: '${GoRouterState.of(context).matchedLocation}/school-details',
          queryParameters: {'schoolId': school.id},
        ).toString(),
        extra: school);
  }
}
