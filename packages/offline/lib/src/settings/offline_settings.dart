import 'package:shared_preferences/shared_preferences.dart';

import 'offline_settings_state.dart';

class OfflineSettings {
  OfflineSettingsState _state = const OfflineSettingsState();
  OfflineSettingsState get state => _state;

  Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    final lastDeleted = preferences.getString('lastDeletedOutDataDate');
    _state = OfflineSettingsState(
      storeOnlyIfOffline: preferences.getBool('storeOnlyIfOffline') ?? false,
      storeInBothOfflineAndOnline:
          preferences.getBool('storeInBothOfflineAndOnline') ?? false,
      howLongDataShouldPersist:
          preferences.getInt('howLongDataShouldPersist') ?? 2,
      dumpOfflineData: preferences.getBool('dumpOfflineData') ?? false,
      autoSyncOnReconnect: preferences.getBool('autoSyncOnReconnect') ?? true,
      lastDeletedOutDataDate:
          lastDeleted == null ? null : DateTime.tryParse(lastDeleted),
    );
  }

  void updateState(OfflineSettingsState state) => _state = state;

  Future<bool> save() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('storeOnlyIfOffline', _state.storeOnlyIfOffline);
    await preferences.setBool(
        'storeInBothOfflineAndOnline', _state.storeInBothOfflineAndOnline);
    await preferences.setBool('dumpOfflineData', _state.dumpOfflineData);
    await preferences.setInt(
        'howLongDataShouldPersist', _state.howLongDataShouldPersist);
    await preferences.setBool(
        'autoSyncOnReconnect', _state.autoSyncOnReconnect);
    return _state.dumpOfflineData;
  }

  Future<void> persistLastDeletedDate(DateTime date) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
        'lastDeletedOutDataDate', date.toIso8601String());
    _state = _state.copyWith(lastDeletedOutDataDate: date);
  }
}
