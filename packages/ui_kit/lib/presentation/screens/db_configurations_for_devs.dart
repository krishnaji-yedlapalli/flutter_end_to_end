import 'package:app_offline/app_offline.dart';
import 'package:flutter/material.dart';

class DbConfigurationDialog extends StatefulWidget {
  const DbConfigurationDialog(
      {required this.manager, this.featureId = 'schools', super.key});
  final OfflineManager manager;
  final String featureId;

  @override
  State<DbConfigurationDialog> createState() => _DbConfigurationDialogState();
}

class _DbConfigurationDialogState extends State<DbConfigurationDialog> {
  late OfflineSettingsState state = widget.manager.settings.state;

  void select(int index, bool checked) {
    setState(() {
      state = switch (index) {
        0 => state.copyWith(storeOnlyIfOffline: checked),
        1 => state.copyWith(
            storeOnlyIfOffline: checked, storeInBothOfflineAndOnline: checked),
        2 => state.copyWith(
            storeOnlyIfOffline: checked,
            storeInBothOfflineAndOnline: checked,
            dumpOfflineData: checked),
        _ => state,
      };
    });
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Offline Settings'),
        content: SingleChildScrollView(
            child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CheckboxListTile(
              title: const Text('Offline Mode'),
              value: state.storeOnlyIfOffline,
              onChanged: (value) => select(0, value ?? false),
            ),
            CheckboxListTile(
              title: const Text('Online & Offline Mode'),
              value: state.storeInBothOfflineAndOnline,
              onChanged: (value) => select(1, value ?? false),
            ),
            DropdownButton<int>(
              value: state.howLongDataShouldPersist,
              items: [2, 5, 10, 15, 20, 25, 30]
                  .map((days) =>
                      DropdownMenuItem(value: days, child: Text('$days days')))
                  .toList(),
              onChanged: (days) => setState(() =>
                  state = state.copyWith(howLongDataShouldPersist: days ?? 2)),
            ),
            CheckboxListTile(
              title: const Text('Dumping Offline Data'),
              value: state.dumpOfflineData &&
                  widget.manager.canDump(widget.featureId),
              onChanged: widget.manager.canDump(widget.featureId)
                  ? (value) => select(2, value ?? false)
                  : null,
            ),
            SwitchListTile(
              title: const Text('Auto-sync on reconnect'),
              value: state.autoSyncOnReconnect,
              onChanged: (value) => setState(
                  () => state = state.copyWith(autoSyncOnReconnect: value)),
            ),
          ],
        )),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () async {
                widget.manager.settings.updateState(state);
                final shouldDump = await widget.manager.settings.save();
                if (shouldDump && widget.manager.canDump(widget.featureId)) {
                  await widget.manager.dump(widget.featureId);
                }
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Save')),
        ],
      );
}
