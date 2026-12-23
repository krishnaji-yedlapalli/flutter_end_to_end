# app_offline

Reusable offline storage and synchronization for Flutter features. The package
provides a repository coordinator, a persistent SQLite operation queue, retrying
sync engine, settings, and a UI-facing `OfflineManager` without UI dependencies.

Call `AppOffline.initialize()` at startup, register every feature before
`manager.start()`, and inject `manager.coordinator` into repositories. A feature
supplies remote and local data sources, sync handlers keyed by entity, retention
and reset functions, and an optional seeder. The coordinator uses local storage
when the monitor reports no connection or the remote source throws
`RemoteUnavailable`. Remote sources should translate only connectivity,
timeout, and server-down failures into that exception.

```dart
manager.registerFeature(OfflineFeature(
  id: 'notes',
  handlers: {'note': noteSyncHandler},
  deleteOutdated: notesLocal.deleteBefore,
  reset: notesLocal.clear,
));
manager.start();
```

SQLite uses `sqflite` on Android, iOS, and macOS. Linux and Windows use
`sqflite_common_ffi`; its current `sqlite3` build hooks bundle SQLite. Web is
unsupported and calls the remote data source directly.
