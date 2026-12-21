import 'package:app_offline/app_offline.dart';
import 'package:flutter/material.dart';

class OfflineQueueSheet extends StatefulWidget {
  const OfflineQueueSheet({required this.manager, super.key});
  final OfflineManager manager;
  @override
  State<OfflineQueueSheet> createState() => _OfflineQueueSheetState();
}

class _OfflineQueueSheetState extends State<OfflineQueueSheet> {
  late Future<List<SyncOperation>> operations = _load();

  Future<List<SyncOperation>> _load() async => [
        ...await widget.manager.pendingOperations(),
        ...await widget.manager.failedOperations(),
      ];

  void refresh() => setState(() => operations = _load());

  @override
  Widget build(BuildContext context) => SafeArea(
          child: FutureBuilder(
        future: operations,
        builder: (context, snapshot) {
          final items = snapshot.data ?? const <SyncOperation>[];
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(shrinkWrap: true, children: [
            const ListTile(title: Text('Offline queue')),
            if (items.isEmpty)
              const ListTile(title: Text('No queued operations')),
            for (final item in items)
              ListTile(
                title:
                    Text('${item.featureId}: ${item.entity} ${item.type.name}'),
                subtitle: Text('${item.status.name} • ${item.attempts} attempts'
                    '${item.lastError == null ? '' : '\n${item.lastError}'}'),
                isThreeLine: item.lastError != null,
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (item.status == SyncOperationStatus.failed)
                    IconButton(
                        tooltip: 'Retry',
                        icon: const Icon(Icons.refresh),
                        onPressed: () async {
                          await widget.manager
                              .retryFailed(operationId: item.id);
                          refresh();
                        }),
                  IconButton(
                      tooltip: 'Discard',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        await widget.manager.discard(item.id!);
                        refresh();
                      }),
                ]),
              ),
          ]);
        },
      ));
}
