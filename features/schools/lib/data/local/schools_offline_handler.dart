import 'package:app_core/core/data/db/offline_handler.dart';

/// Schools can override individual offline operations while reusing defaults.
class SchoolsOfflineHandler extends OfflineHandler {
  SchoolsOfflineHandler({
    required super.registry,
    required super.config,
    required super.queue,
    required super.networkClient,
    required super.importer,
  });
}
