import '../abstractions/remote_unavailable.dart';

sealed class OfflineEvent {
  const OfflineEvent();
}

class FellBackToLocal extends OfflineEvent {
  const FellBackToLocal(this.featureId, this.reason);
  final String featureId;
  final UnavailableReason reason;
}

class OperationQueued extends OfflineEvent {
  const OperationQueued(this.featureId, this.entity, this.entityId);
  final String featureId;
  final String entity;
  final String entityId;
}

class SyncFinished extends OfflineEvent {
  const SyncFinished(this.succeeded, this.failed);
  final int succeeded;
  final int failed;
}
