import 'package:app_offline/app_offline.dart';
import 'package:flutter/material.dart';

import 'offline_queue_sheet.dart';

class OfflineSyncButton extends StatelessWidget {
  const OfflineSyncButton({required this.manager, super.key});
  final OfflineManager manager;

  @override
  Widget build(BuildContext context) {
    if (!manager.isSupported) return const SizedBox.shrink();
    return StreamBuilder<int>(
      stream: manager.pendingCount,
      initialData: 0,
      builder: (context, pending) => StreamBuilder<int>(
        stream: manager.failedCount,
        initialData: 0,
        builder: (context, failed) => StreamBuilder<SyncStatus>(
          stream: manager.syncStatus,
          initialData: const SyncIdle(),
          builder: (context, status) {
            final syncing = status.data is Syncing;
            return Row(mainAxisSize: MainAxisSize.min, children: [
              Badge(
                  label: Text('${pending.data ?? 0}'),
                  child: ElevatedButton(
                    onPressed: syncing ? null : () => manager.syncNow(),
                    child: Text(syncing ? 'Syncing' : 'Sync'),
                  )),
              if ((failed.data ?? 0) > 0 || (pending.data ?? 0) > 0)
                IconButton(
                  tooltip: '${failed.data} failed operations',
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    builder: (_) => OfflineQueueSheet(manager: manager),
                  ),
                  icon: Badge(
                      label: Text('${failed.data}'),
                      child: const Icon(Icons.error_outline)),
                ),
            ]);
          },
        ),
      ),
    );
  }
}
