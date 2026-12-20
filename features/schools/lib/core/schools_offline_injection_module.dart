import 'package:app_core/core/data/db/db_config_repository.dart';
import 'package:app_core/core/data/db/db_handler.dart';
import 'package:app_core/core/data/db/db_handler_registry.dart';
import 'package:app_core/core/data/db/offline_handler.dart';
import 'package:app_core/core/data/db/pending_request_store.dart';
import 'package:app_core/core/data/db/sqlite_database.dart';
import 'package:app_core/core/data/network/network_client.dart';
import 'package:app_core/core/data/network/network_injection_module.dart';
import 'package:app_core/core/device/config/device_configurations.dart';
import 'package:get_it/get_it.dart';
import 'package:schools/data/local/schools_archive_importer.dart';
import 'package:schools/data/local/schools_db_handler.dart';
import 'package:schools/data/local/schools_offline_handler.dart';

class SchoolsOfflineInjectionModule {
  static const _databaseName = 'schools';
  final GetIt _injector = GetIt.instance;

  static Future<void>? _registration;

  Future<void> registerDependencies() =>
      _registration ??= _register().whenComplete(() => _registration = null);

  Future<void> _register() async {
    if (!DeviceConfiguration.isOfflineSupportedDevice) return;
    if (!_injector.isRegistered<AppDatabase>(instanceName: _databaseName)) {
      final database = await SqliteDatabase.open(
        name: 'school',
        version: 5,
        onCreate: SchoolsDbHandler.createSchema,
        onUpgrade: SchoolsDbHandler.upgradeSchema,
      );
      _injector.registerSingleton<AppDatabase>(database,
          instanceName: _databaseName, dispose: (database) => database.close());
    }
    if (!_injector.isRegistered<SchoolsDbHandler>()) {
      _injector.registerSingleton<SchoolsDbHandler>(SchoolsDbHandler(
          _injector<AppDatabase>(instanceName: _databaseName),
          queue: _injector<PendingRequestStore>()));
    }
    final handler = _injector<SchoolsDbHandler>();
    if (!_injector.isRegistered<SchoolsOfflineHandler>()) {
      final registry = DbHandlerRegistry()..register(handler);
      final offline = SchoolsOfflineHandler(
        registry: registry,
        config: _injector<DbConfigRepository>(),
        queue: _injector<PendingRequestStore>(),
        networkClient: () =>
            _injector<NetworkClient>(instanceName: NetworkClientName.firebase),
        importer: SchoolsArchiveImporter(handler).importData,
      );
      _injector.registerSingleton<SchoolsOfflineHandler>(offline,
          dispose: (handler) => handler.dispose());
      // Default application consumers currently serve the Schools journey.
      if (!_injector.isRegistered<OfflineHandler>()) {
        _injector.registerSingleton<OfflineHandler>(offline);
      }
    }
  }
}
