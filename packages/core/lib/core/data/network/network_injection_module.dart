import 'package:app_core/core/data/network/network_client.dart';
import 'package:app_core/core/session/main_session.dart';
import 'package:get_it/get_it.dart';

abstract class NetworkClientName {
  static const String main = 'main';
  static const String dailyTracker = 'dailyTracker';
}

class NetworkInjectionModule {
  static Future<void> reset() async {
    final getIt = GetIt.instance;
    for (final name in [NetworkClientName.main, null]) {
      if (getIt.isRegistered<NetworkClient>(instanceName: name)) {
        await getIt.unregister<NetworkClient>(instanceName: name);
      }
    }
    if (getIt.isRegistered<MainSession>()) {
      await getIt.unregister<MainSession>();
    }
  }
}
