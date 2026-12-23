import 'package:app_core/core/data/network/app_failure.dart';

import '../abstractions/connectivity_monitor.dart';
import '../abstractions/offline_logger.dart';
import '../abstractions/platform_support.dart';
import '../abstractions/remote_unavailable.dart';
import '../models/offline_event.dart';
import '../models/sync_operation.dart';
import '../settings/offline_settings.dart';
import '../storage/pending_operation_store.dart';

abstract class OfflineCoordinator {
  Future<T> read<T>({
    required String feature,
    required Future<T> Function() remote,
    required Future<T> Function() local,
  });

  Future<T> write<T>({
    required String feature,
    required String entity,
    required String entityId,
    required Map<String, dynamic> payload,
    Map<String, dynamic>? context,
    int priority = 0,
    required Future<T> Function() remote,
    required Future<T> Function() local,
  });

  Future<void> delete({
    required String feature,
    required String entity,
    required String entityId,
    Map<String, dynamic>? context,
    int priority = 0,
    required Future<void> Function() remote,
    required Future<void> Function() local,
  });
}

class DefaultOfflineCoordinator implements OfflineCoordinator {
  DefaultOfflineCoordinator({
    required ConnectivityMonitor connectivity,
    required OfflinePlatformSupport platform,
    required OfflineSettings settings,
    required PendingOperationStore store,
    required OfflineLogger logger,
    required void Function(OfflineEvent) emit,
    required Future<void> Function() queueChanged,
  })  : _connectivity = connectivity,
        _platform = platform,
        _settings = settings,
        _store = store,
        _logger = logger,
        _emit = emit,
        _queueChanged = queueChanged;

  final ConnectivityMonitor _connectivity;
  final OfflinePlatformSupport _platform;
  final OfflineSettings _settings;
  final PendingOperationStore _store;
  final OfflineLogger _logger;
  final void Function(OfflineEvent) _emit;
  final Future<void> Function() _queueChanged;

  bool get _enabled => _platform.isSupported && _settings.state.storeData;

  @override
  Future<T> read<T>({
    required String feature,
    required Future<T> Function() remote,
    required Future<T> Function() local,
  }) async {
    if (!_enabled) return remote();
    if (!_connectivity.isConnected) {
      _emit(FellBackToLocal(feature, UnavailableReason.noConnection));
      return local();
    }
    try {
      return await remote();
    } on AppFailure catch (error, stack) {
      if (!error.isRemoteUnavailable) rethrow;
      final reason = _reasonFor(error);
      _logger.fallback(feature, reason, error, stack);
      _emit(FellBackToLocal(feature, reason));
      return local();
    }
  }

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
      _mutate(
        feature: feature,
        entity: entity,
        entityId: entityId,
        type: SyncOperationType.upsert,
        payload: payload,
        context: context,
        priority: priority,
        remote: remote,
        local: local,
      );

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
      _mutate<void>(
        feature: feature,
        entity: entity,
        entityId: entityId,
        type: SyncOperationType.delete,
        context: context,
        priority: priority,
        remote: remote,
        local: local,
      );

  Future<T> _mutate<T>({
    required String feature,
    required String entity,
    required String entityId,
    required SyncOperationType type,
    Map<String, dynamic>? payload,
    Map<String, dynamic>? context,
    required int priority,
    required Future<T> Function() remote,
    required Future<T> Function() local,
  }) async {
    if (!_enabled) return remote();
    if (!_connectivity.isConnected) {
      return _saveAndQueue(
          feature, entity, entityId, type, payload, context, priority, local);
    }
    try {
      final result = await remote();
      if (_settings.state.storeInBothOfflineAndOnline ||
          _settings.state.dumpOfflineData) {
        try {
          await local();
        } catch (error, stack) {
          _logger.error(error, stack, reason: 'Local write-through failed');
        }
      }
      return result;
    } on AppFailure catch (error, stack) {
      if (!error.isRemoteUnavailable) rethrow;
      final reason = _reasonFor(error);
      _logger.fallback(feature, reason, error, stack);
      _emit(FellBackToLocal(feature, reason));
      return _saveAndQueue(feature, entity, entityId, type, payload, context,
          priority, local);
    }
  }

  UnavailableReason _reasonFor(AppFailure failure) => switch (failure.kind) {
    AppFailureKind.noInternet => UnavailableReason.noConnection,
    AppFailureKind.timeout => UnavailableReason.timeout,
    _ => UnavailableReason.serverError,
  };

  Future<T> _saveAndQueue<T>(
    String feature,
    String entity,
    String entityId,
    SyncOperationType type,
    Map<String, dynamic>? payload,
    Map<String, dynamic>? context,
    int priority,
    Future<T> Function() local,
  ) async {
    final result = await local();
    await _store.enqueue(SyncOperation(
      featureId: feature,
      entity: entity,
      entityId: entityId,
      type: type,
      payload: payload,
      context: context,
      priority: priority,
      createdAt: DateTime.now(),
    ));
    await _queueChanged();
    _emit(OperationQueued(feature, entity, entityId));
    return result;
  }
}
