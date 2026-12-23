import '../models/sync_operation.dart';

abstract class SyncHandler {
  Future<void> push(SyncOperation operation);
}
