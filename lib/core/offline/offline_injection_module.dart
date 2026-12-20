import 'package:app_core/core/data/db/db_config_repository.dart';
import 'package:app_core/core/data/db/db_handler.dart';
import 'package:app_core/core/data/db/db_handler_registry.dart';
import 'package:app_core/core/data/db/pending_request_store.dart';
import 'package:app_core/core/data/db/sqlite_database.dart';
import 'package:app_core/core/data/utils/abstract_db_handler.dart';
import 'package:app_core/core/device/config/device_configurations.dart';
import 'package:get_it/get_it.dart';
import 'package:sample_latest/core/offline/data/sqlite_pending_request_store.dart';

class OfflineInjectionModule {
  OfflineInjectionModule._();

  static final OfflineInjectionModule _instance = OfflineInjectionModule._();

  factory OfflineInjectionModule() => _instance;

  final GetIt _injector = GetIt.instance;

  Future<void>? _registration;

  Future<void> registerDependencies() =>
      _registration ??= _register().whenComplete(() => _registration = null);

  Future<void> _register({
    Iterable<DbHandler> handlers = const [],
  }) async {
    if (!DeviceConfiguration.isOfflineSupportedDevice) return;
    if (!_injector.isRegistered<AppDatabase>(instanceName: 'offline.queue')) {
      final database = await SqliteDatabase.open(
        name: 'common',
        version: 5,
        onCreate: SqlitePendingRequestStore.createSchema,
        onUpgrade: SqlitePendingRequestStore.upgradeSchema,
      );
      _injector.registerSingleton<AppDatabase>(database,
          instanceName: 'offline.queue',
          dispose: (database) => database.close());
    }
    if (!_injector.isRegistered<PendingRequestStore>()) {
      _injector.registerSingleton<PendingRequestStore>(
          SqlitePendingRequestStore(
              _injector<AppDatabase>(instanceName: 'offline.queue')));
    }
    await _registerRepository();
    _registerDbHandlers(handlers);
  }

  Future<void> _registerRepository() async {
    if (!_injector.isRegistered<DbConfigRepository>()) {
      final repository = DbConfigRepository();
      await repository.load();
      _injector.registerSingleton<DbConfigRepository>(repository);
    }
  }

  void _registerDbHandlers(Iterable<DbHandler> handlers) {
    final registry = _injector.isRegistered<DbHandlerRegistry>()
        ? _injector<DbHandlerRegistry>()
        : _injector.registerSingleton<DbHandlerRegistry>(DbHandlerRegistry());

    for (final handler in handlers) {
      registry.register(handler);
    }
  }
}
