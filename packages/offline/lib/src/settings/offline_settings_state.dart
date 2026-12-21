import 'package:equatable/equatable.dart';

class OfflineSettingsState extends Equatable {
  const OfflineSettingsState({
    this.storeOnlyIfOffline = false,
    this.storeInBothOfflineAndOnline = false,
    this.howLongDataShouldPersist = 2,
    this.dumpOfflineData = false,
    this.autoSyncOnReconnect = true,
    this.lastDeletedOutDataDate,
  });

  final bool storeOnlyIfOffline;
  final bool storeInBothOfflineAndOnline;
  final int howLongDataShouldPersist;
  final bool dumpOfflineData;
  final bool autoSyncOnReconnect;
  final DateTime? lastDeletedOutDataDate;

  bool get storeData =>
      storeOnlyIfOffline || storeInBothOfflineAndOnline || dumpOfflineData;
  bool get deleteOfflineDataOnceSuccess =>
      storeOnlyIfOffline && !storeInBothOfflineAndOnline && !dumpOfflineData;
  bool get isOutDatedDataNeedsToBeDeleted =>
      storeInBothOfflineAndOnline || dumpOfflineData;

  OfflineSettingsState copyWith({
    bool? storeOnlyIfOffline,
    bool? storeInBothOfflineAndOnline,
    int? howLongDataShouldPersist,
    bool? dumpOfflineData,
    bool? autoSyncOnReconnect,
    DateTime? lastDeletedOutDataDate,
  }) =>
      OfflineSettingsState(
        storeOnlyIfOffline: storeOnlyIfOffline ?? this.storeOnlyIfOffline,
        storeInBothOfflineAndOnline:
            storeInBothOfflineAndOnline ?? this.storeInBothOfflineAndOnline,
        howLongDataShouldPersist:
            howLongDataShouldPersist ?? this.howLongDataShouldPersist,
        dumpOfflineData: dumpOfflineData ?? this.dumpOfflineData,
        autoSyncOnReconnect: autoSyncOnReconnect ?? this.autoSyncOnReconnect,
        lastDeletedOutDataDate:
            lastDeletedOutDataDate ?? this.lastDeletedOutDataDate,
      );

  @override
  List<Object?> get props => [
        storeOnlyIfOffline,
        storeInBothOfflineAndOnline,
        howLongDataShouldPersist,
        dumpOfflineData,
        autoSyncOnReconnect,
        lastDeletedOutDataDate,
      ];
}
