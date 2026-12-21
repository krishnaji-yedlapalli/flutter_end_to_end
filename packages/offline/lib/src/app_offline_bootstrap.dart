import 'abstractions/connectivity_monitor.dart';
import 'abstractions/offline_logger.dart';
import 'abstractions/platform_support.dart';
import 'coordinator/offline_coordinator.dart';
import 'defaults/defaults.dart';
import 'manager/offline_feature_registry.dart';
import 'manager/offline_manager.dart';
import 'settings/offline_settings.dart';
import 'storage/sqlite_database.dart';
import 'storage/sqlite_pending_operation_store.dart';
import 'sync/sync_engine.dart';

class AppOffline {
  static Future<OfflineManager> initialize({
    ConnectivityMonitor? connectivity,
    OfflineLogger? logger,
    OfflinePlatformSupport? platform,
    SyncEngineConfig? config,
  }) async {
    final support = platform ?? const DefaultPlatformSupport();
    final settings = OfflineSettings();
    await settings.load();
    final registry = OfflineFeatureRegistry();
    if (!support.isSupported) {
      return OfflineManager(
        isSupported: false,
        coordinator: const _RemoteOnlyCoordinator(),
        settings: settings,
        registry: registry,
      );
    }
    final monitor = connectivity ?? CoreConnectivityMonitor();
    final offlineLogger = logger ?? CrashlyticsOfflineLogger(() => null);
    final database = LazyAppDatabase(SqlitePendingOperationStore.openDatabase);
    final store = SqlitePendingOperationStore(database);
    final engine = SyncEngine(
      store: store,
      registry: registry,
      connectivity: monitor,
      settings: settings,
      logger: offlineLogger,
      config: config ?? const SyncEngineConfig(),
    );
    late OfflineManager manager;
    final coordinator = DefaultOfflineCoordinator(
      connectivity: monitor,
      platform: support,
      settings: settings,
      store: store,
      logger: offlineLogger,
      emit: (event) => manager.emit(event),
      queueChanged: engine.refreshCounts,
    );
    manager = OfflineManager(
      isSupported: true,
      coordinator: coordinator,
      settings: settings,
      registry: registry,
      engine: engine,
      store: store,
    );
    return manager;
  }
}

class _RemoteOnlyCoordinator implements OfflineCoordinator {
  const _RemoteOnlyCoordinator();
  @override
  Future<T> read<T>({
    required String feature,
    required Future<T> Function() remote,
    required Future<T> Function() local,
  }) =>
      remote();

  @override
  Future<T> write<T>({
    required String feature,
    required String entity,
    required String entityId,
    required Map<String, dynamic> payload,
    Map<String, dynamic>? context,
    int priority = 0,
    required Future<T> Function() remote,
    required Future<T> Function() local,
  }) =>
      remote();

  @override
  Future<void> delete({
    required String feature,
    required String entity,
    required String entityId,
    Map<String, dynamic>? context,
    int priority = 0,
    required Future<void> Function() remote,
    required Future<void> Function() local,
  }) =>
      remote();
}
