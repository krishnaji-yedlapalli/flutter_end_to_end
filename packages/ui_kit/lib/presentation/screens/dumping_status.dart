import 'package:app_offline/app_offline.dart';
import 'package:flutter/material.dart';

class DumpingStatusView extends StatelessWidget {
  const DumpingStatusView(
      {required this.manager, required this.featureId, super.key});
  final OfflineManager manager;
  final String featureId;

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Importing offline data'),
        content: StreamBuilder<OfflineDumpStatus?>(
          stream: manager.dumpStatus,
          builder: (context, snapshot) {
            final status = snapshot.data;
            if (status == null) return const SizedBox.shrink();
            return Column(mainAxisSize: MainAxisSize.min, children: [
          Image.asset(
            status.percentage >= 100
                ? 'asset/gifs/happy.gif'
                : 'asset/gifs/waiting.gif',
            package: 'ui_kit', height: 80,
          ),
              Text(status.title),
              const SizedBox(height: 12),
              LinearProgressIndicator(value: status.percentage / 100),
              Text('${status.percentage}%'),
            ]);
          },
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Run in Background'))
        ],
      );
}
