import 'dart:async';

import 'package:app_core/core/data/network/app_failure.dart';

import 'package:rxdart/rxdart.dart';

import '../abstractions/connectivity_monitor.dart';
import '../abstractions/offline_logger.dart';
import '../manager/offline_feature_registry.dart';
import '../models/sync_operation.dart';
import '../models/sync_status.dart';
import '../settings/offline_settings.dart';
import '../storage/pending_operation_store.dart';

class SyncEngineConfig {
  const SyncEngineConfig({
    this.maxAttempts = 5,
    this.initialBackoff = const Duration(seconds: 15),
    this.maxBackoff = const Duration(minutes: 5),
    this.reconnectDebounce = const Duration(seconds: 2),
  });

  final int maxAttempts;
  final Duration initialBackoff;
  final Duration maxBackoff;
  final Duration reconnectDebounce;
}

class SyncEngine {
  SyncEngine({
    required PendingOperationStore store,
    required OfflineFeatureRegistry registry,
    required ConnectivityMonitor connectivity,
    required OfflineSettings settings,
    required OfflineLogger logger,
    this.config = const SyncEngineConfig(),
  })  : _store = store,
        _registry = registry,
        _connectivity = connectivity,
        _settings = settings,
        _logger = logger;

  final PendingOperationStore _store;
  final OfflineFeatureRegistry _registry;
  final ConnectivityMonitor _connectivity;
  final OfflineSettings _settings;
  final OfflineLogger _logger;
  final SyncEngineConfig config;
  final _pending = BehaviorSubject<int>.seeded(0);
  final _failed = BehaviorSubject<int>.seeded(0);
  final _status = BehaviorSubject<SyncStatus>.seeded(const SyncIdle());
  StreamSubscription<bool>? _subscription;
  Timer? _reconnectTimer;
  Timer? _retryTimer;
  Future<SyncResult>? _running;

  Stream<int> get pendingCount => _pending.stream;
  Stream<int> get failedCount => _failed.stream;
  Stream<SyncStatus> get status => _status.stream;

  void start() {
    if (_subscription != null) return;
    _subscription = _connectivity.onChanged.listen((connected) {
      if (connected && _settings.state.autoSyncOnReconnect) {
        _reconnectTimer?.cancel();
        _reconnectTimer = Timer(config.reconnectDebounce, () => syncNow());
      }
    });
    unawaited(refreshCounts());
    unawaited(syncNow());
  }

  Future<void> refreshCounts() async {
    _pending.add(await _store.count(SyncOperationStatus.pending));
    _failed.add(await _store.count(SyncOperationStatus.failed));
  }

  Future<SyncResult> syncNow({String? featureId}) =>
      _running ??= _sync(featureId).whenComplete(() => _running = null);

  Future<SyncResult> _sync(String? featureId) async {
    if (!_connectivity.isConnected) {
      await refreshCounts();
      return SyncResult(remaining: _pending.value);
    }
    var succeeded = 0;
    var failed = 0;
    final due = (await _store.readDue(DateTime.now()))
        .where((op) => featureId == null || op.featureId == featureId)
        .toList();
    _status.add(Syncing(0, due.length));
    try {
      for (var index = 0; index < due.length; index++) {
        final op = due[index];
        _status.add(Syncing(index + 1, due.length));
        final feature = _registry[op.featureId];
        final handler = feature?.handlers[op.entity];
        if (handler == null) continue;
        try {
          await handler.push(op);
          if (_settings.state.deleteOfflineDataOnceSuccess &&
              op.type == SyncOperationType.upsert) {
            await feature?.onSynced?.call(op);
          }
          await _store.delete(op.id!);
          succeeded++;
        } on AppFailure catch (error, stack) {
          if (!error.isRemoteUnavailable) {
            await _store.markFailed(op.id!, op.attempts + 1, error.toString());
            _logger.error(error, stack, reason: 'Permanent sync failure');
            failed++;
            continue;
          }
          final attempts = op.attempts + 1;
          if (attempts >= config.maxAttempts) {
            await _store.markFailed(op.id!, attempts, error.toString());
            _logger.error(error, stack, reason: 'Sync retry limit');
            failed++;
          } else {
            final delay = _backoff(attempts);
            await _store.markAttempt(
                op.id!, attempts, DateTime.now().add(delay), error.toString());
            _retryTimer?.cancel();
            _retryTimer = Timer(delay, () => syncNow());
          }
          break;
        } catch (error, stack) {
          await _store.markFailed(op.id!, op.attempts + 1, error.toString());
          _logger.error(error, stack, reason: 'Permanent sync failure');
          failed++;
        }
      }
      await refreshCounts();
      await runRetention();
      return SyncResult(
          succeeded: succeeded, failed: failed, remaining: _pending.value);
    } finally {
      _status.add(const SyncIdle());
    }
  }

  Duration _backoff(int attempts) {
    final multiplier = 1 << (attempts - 1).clamp(0, 30);
    final milliseconds = config.initialBackoff.inMilliseconds * multiplier;
    return Duration(
        milliseconds: milliseconds.clamp(0, config.maxBackoff.inMilliseconds));
  }

  Future<void> retryFailed({int? operationId}) async {
    await _store.retry(operationId: operationId);
    await refreshCounts();
    await syncNow();
  }

  Future<void> discard(int operationId) async {
    await _store.delete(operationId);
    await refreshCounts();
  }

  Future<List<SyncOperation>> operations({SyncOperationStatus? status}) =>
      _store.operations(status: status);

  Future<void> runRetention() async {
    final state = _settings.state;
    if (!state.isOutDatedDataNeedsToBeDeleted) return;
    final last = state.lastDeletedOutDataDate;
    final now = DateTime.now();
    if (last != null && now.difference(last) < const Duration(days: 1)) return;
    final unsynced = await _store.operations();
    final protected = unsynced.map((op) => op.featureId).toSet();
    final cutoff = now
        .subtract(Duration(days: state.howLongDataShouldPersist))
        .millisecondsSinceEpoch;
    for (final feature in _registry.features) {
      if (!protected.contains(feature.id)) await feature.deleteOutdated(cutoff);
    }
    await _settings.persistLastDeletedDate(now);
  }

  Future<void> dispose() async {
    _reconnectTimer?.cancel();
    _retryTimer?.cancel();
    await _subscription?.cancel();
    await _pending.close();
    await _failed.close();
    await _status.close();
  }
}
