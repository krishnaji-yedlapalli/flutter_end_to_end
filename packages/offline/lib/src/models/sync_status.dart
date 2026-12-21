sealed class SyncStatus {
  const SyncStatus();
}

class SyncIdle extends SyncStatus {
  const SyncIdle();
}

class Syncing extends SyncStatus {
  const Syncing(this.current, this.total);
  final int current;
  final int total;
}

class SyncResult {
  const SyncResult({this.succeeded = 0, this.failed = 0, this.remaining = 0});
  final int succeeded;
  final int failed;
  final int remaining;
}
