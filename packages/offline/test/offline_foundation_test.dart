import 'package:app_offline/app_offline.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _Monitor implements ConnectivityMonitor {
  _Monitor(this.isConnected);
  @override
  final bool isConnected;
  @override
  Stream<bool> get onChanged => const Stream.empty();
}

class _Platform implements OfflinePlatformSupport {
  const _Platform();
  @override
  bool get isSupported => true;
}

class _Logger implements OfflineLogger {
  @override
  void error(Object error, StackTrace? stack, {String? reason}) {}
  @override
  void fallback(String featureId, UnavailableReason reason, Object error,
      StackTrace? stack) {}
}

class _Handler implements SyncHandler {
  _Handler(this.pushOperation);
  final Future<void> Function(SyncOperation) pushOperation;
  @override
  Future<void> push(SyncOperation operation) => pushOperation(operation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  test('settings persist and preserve cumulative mode flags', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = OfflineSettings();
    settings.updateState(const OfflineSettingsState(
      storeOnlyIfOffline: true,
      storeInBothOfflineAndOnline: true,
      dumpOfflineData: true,
      autoSyncOnReconnect: false,
    ));
    await settings.save();
    final loaded = OfflineSettings();
    await loaded.load();
    expect(loaded.state.dumpOfflineData, true);
    expect(loaded.state.storeData, true);
    expect(loaded.state.isOutDatedDataNeedsToBeDeleted, true);
    expect(loaded.state.autoSyncOnReconnect, false);
  });

  test('queue coalesces and orders by priority', () async {
    final database = await SqlitePendingOperationStore.openDatabase(
        factory: databaseFactoryFfi, path: inMemoryDatabasePath);
    final store =
        SqlitePendingOperationStore(LazyAppDatabase(() async => database));
    final now = DateTime.fromMillisecondsSinceEpoch(
        DateTime.now().millisecondsSinceEpoch);
    SyncOperation op(String id, int priority) => SyncOperation(
          featureId: 'notes',
          entity: 'note',
          entityId: id,
          type: SyncOperationType.upsert,
          payload: {'id': id},
          priority: priority,
          createdAt: now,
        );
    await store.enqueue(op('a', 20));
    await store.enqueue(op('b', 10));
    await store.enqueue(op('a', 5));
    final due = await store.readDue(now);
    expect(due.map((item) => item.entityId), ['a', 'b']);
    expect(await store.count(SyncOperationStatus.pending), 2);
    await database.close();
  });

  test('coordinator queues a write when offline', () async {
    final database = await SqlitePendingOperationStore.openDatabase(
        factory: databaseFactoryFfi, path: inMemoryDatabasePath);
    final store =
        SqlitePendingOperationStore(LazyAppDatabase(() async => database));
    final settings = OfflineSettings();
    settings.updateState(const OfflineSettingsState(storeOnlyIfOffline: true));
    final events = <OfflineEvent>[];
    var remoteCalled = false;
    final coordinator = DefaultOfflineCoordinator(
      connectivity: _Monitor(false),
      platform: const _Platform(),
      settings: settings,
      store: store,
      logger: _Logger(),
      emit: events.add,
      queueChanged: () async {},
    );
    final result = await coordinator.write<String>(
      feature: 'notes',
      entity: 'note',
      entityId: 'n1',
      payload: {'id': 'n1'},
      remote: () async {
        remoteCalled = true;
        return 'remote';
      },
      local: () async => 'local',
    );
    expect(result, 'local');
    expect(remoteCalled, false);
    expect(await store.count(SyncOperationStatus.pending), 1);
    expect(events.whereType<OperationQueued>(), hasLength(1));
    await database.close();
  });

  test('operation map round trip keeps payload and retry state', () {
    final now = DateTime.fromMillisecondsSinceEpoch(
        DateTime.now().millisecondsSinceEpoch);
    final operation = SyncOperation(
      id: 8, featureId: 'schools', entity: 'student', entityId: 's1',
      type: SyncOperationType.upsert, payload: const {'name': 'Ada'},
      context: const {'schoolId': 'school1'}, priority: 13, attempts: 2,
      createdAt: now, nextAttemptAt: now.add(const Duration(seconds: 15)),
    );
    expect(SyncOperation.fromMap(operation.toMap()), operation);
  });

  test('sync engine replays in priority order', () async {
    final database = await SqlitePendingOperationStore.openDatabase(
      factory: databaseFactoryFfi, path: inMemoryDatabasePath);
    final store = SqlitePendingOperationStore(
        LazyAppDatabase(() async => database));
    final registry = OfflineFeatureRegistry();
    final pushed = <String>[];
    registry.register(OfflineFeature(
      id: 'notes',
      handlers: {'note': _Handler((op) async => pushed.add(op.entityId))},
      deleteOutdated: (_) async {}, reset: () async {},
    ));
    final now = DateTime.now();
    for (final (id, priority) in [('late', 20), ('early', 10)]) {
      await store.enqueue(SyncOperation(
        featureId: 'notes', entity: 'note', entityId: id,
        type: SyncOperationType.upsert, priority: priority, createdAt: now,
      ));
    }
    final engine = SyncEngine(
      store: store, registry: registry, connectivity: _Monitor(true),
      settings: OfflineSettings(), logger: _Logger(),
    );
    final result = await engine.syncNow();
    expect(pushed, ['early', 'late']);
    expect(result.succeeded, 2);
    expect(await store.count(SyncOperationStatus.pending), 0);
    await engine.dispose();
    await database.close();
  });
}
