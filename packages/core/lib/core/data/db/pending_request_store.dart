import 'package:app_core/core/data/models/queue_item/queue_item.dart';

/// Persistent pending requests shared by offline features.
abstract class PendingRequestStore {
  Future<int> enqueue(QueueItem request);
  Future<List<QueueItem>> readAll();
  Future<int> count();
  Future<int> delete(int queueId);
  Future<void> clear();
}
