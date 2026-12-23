import 'dart:async';

import 'package:rxdart/rxdart.dart';

import '../abstractions/offline_feature.dart';
import '../coordinator/offline_coordinator.dart';
import '../models/offline_event.dart';
import '../models/sync_operation.dart';
import '../models/sync_status.dart';
import '../settings/offline_settings.dart';
import '../storage/pending_operation_store.dart';
import '../sync/sync_engine.dart';
import 'offline_feature_registry.dart';

class OfflineDumpStatus {
  const OfflineDumpStatus(this.title, this.percentage);
  final String title;
  final int percentage;
}

class OfflineManager {
  OfflineManager({
    required this.isSupported,
    required this.coordinator,
    required this.settings,
    required OfflineFeatureRegistry registry,
    SyncEngine? engine,
    PendingOperationStore? store,
  })  : _registry = registry,
        _engine = engine,
        _store = store;

  final bool isSupported;
  final OfflineCoordinator coordinator;
  final OfflineSettings settings;
  final OfflineFeatureRegistry _registry;
  final SyncEngine? _engine;
  final PendingOperationStore? _store;
  final _events = PublishSubject<OfflineEvent>();
  final _dumpStatus = BehaviorSubject<OfflineDumpStatus?>.seeded(null);
  bool _dumping = false;

  Stream<int> get pendingCount => _engine?.pendingCount ?? Stream.value(0);
  Stream<int> get failedCount => _engine?.failedCount ?? Stream.value(0);
  Stream<SyncStatus> get syncStatus =>
      _engine?.status ?? Stream.value(const SyncIdle());
  Stream<OfflineDumpStatus?> get dumpStatus => _dumpStatus.stream;
  Stream<OfflineEvent> get events => _events.stream;

  void emit(OfflineEvent event) => _events.add(event);
  void registerFeature(OfflineFeature feature) => _registry.register(feature);
  void start() => _engine?.start();
  Future<SyncResult> syncNow({String? featureId}) =>
      _engine?.syncNow(featureId: featureId) ??
      Future.value(const SyncResult());
  Future<void> retryFailed({int? operationId}) =>
      _engine?.retryFailed(operationId: operationId) ?? Future.value();
  Future<void> discard(int operationId) =>
      _engine?.discard(operationId) ?? Future.value();
  Future<List<SyncOperation>> pendingOperations() =>
      _engine?.operations(status: SyncOperationStatus.pending) ??
      Future.value([]);
  Future<List<SyncOperation>> failedOperations() =>
      _engine?.operations(status: SyncOperationStatus.failed) ??
      Future.value([]);
  bool canDump(String featureId) =>
      isSupported && _registry[featureId]?.seeder != null;

  Future<bool> dump(String featureId) async {
    final seeder = _registry[featureId]?.seeder;
    if (!isSupported || seeder == null || _dumping) return false;
    _dumping = true;
    try {
      await syncNow(featureId: featureId);
      final unsynced = await _store?.operations();
      if (unsynced != null &&
          unsynced.any((operation) => operation.featureId == featureId)) {
        return false;
      }
      _dumpStatus.add(const OfflineDumpStatus('Starting', 0));
      await seeder((title, percentage) {
        _dumpStatus.add(OfflineDumpStatus(title, percentage));
      });
      _dumpStatus.add(const OfflineDumpStatus('Complete', 100));
      return true;
    } finally {
      _dumping = false;
      _dumpStatus.add(null);
    }
  }

  Future<void> reset(String featureId) async {
    final feature = _registry[featureId];
    if (feature == null) return;
    await feature.reset();
    await _store?.deleteByFeature(featureId);
    await _engine?.refreshCounts();
  }

  Future<void> dispose() async {
    await _engine?.dispose();
    await _events.close();
    await _dumpStatus.close();
  }
}
