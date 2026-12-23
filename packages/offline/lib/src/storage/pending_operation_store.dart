import '../models/sync_operation.dart';

abstract class PendingOperationStore {
  Future<int> enqueue(SyncOperation operation);
  Future<List<SyncOperation>> readDue(DateTime now);
  Future<List<SyncOperation>> operations({SyncOperationStatus? status});
  Future<int> count(SyncOperationStatus status);
  Future<void> markAttempt(
      int id, int attempts, DateTime nextAttemptAt, String error);
  Future<void> markFailed(int id, int attempts, String error);
  Future<void> retry({int? operationId});
  Future<void> delete(int id);
  Future<void> deleteByFeature(String featureId);
}
