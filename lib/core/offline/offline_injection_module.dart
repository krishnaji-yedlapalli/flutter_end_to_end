import 'package:app_core/core/firebase/services/firebase_crashlytics_service.dart';
import 'package:app_offline/app_offline.dart';
import 'package:get_it/get_it.dart';

class OfflineInjectionModule {
  final GetIt _injector = GetIt.instance;
  Future<void>? _registration;

  Future<void> registerDependencies() =>
      _registration ??= _register().whenComplete(() => _registration = null);

  Future<void> _register() async {
    if (_injector.isRegistered<OfflineManager>()) return;
    final manager = await AppOffline.initialize(
      logger: CrashlyticsOfflineLogger(() =>
          _injector.isRegistered<FirebaseCrashlyticsService>()
              ? _injector<FirebaseCrashlyticsService>()
              : null),
    );
    _injector.registerSingleton<OfflineManager>(manager,
        dispose: (manager) => manager.dispose());
    _injector.registerSingleton<OfflineCoordinator>(manager.coordinator);
  }
}
