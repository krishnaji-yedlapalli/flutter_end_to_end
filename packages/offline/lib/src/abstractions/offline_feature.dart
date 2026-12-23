import '../models/sync_operation.dart';
import 'sync_handler.dart';

typedef SeedProgress = void Function(String title, int percentage);
typedef OfflineSeeder = Future<void> Function(SeedProgress report);

class OfflineFeature {
  const OfflineFeature({
    required this.id,
    required this.handlers,
    required this.deleteOutdated,
    required this.reset,
    this.seeder,
    this.onSynced,
  });

  final String id;
  final Map<String, SyncHandler> handlers;
  final Future<void> Function(int cutoffMillis) deleteOutdated;
  final Future<void> Function() reset;
  final OfflineSeeder? seeder;
  final Future<void> Function(SyncOperation operation)? onSynced;
}
