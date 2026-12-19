typedef ImportProgress = void Function(String title, int percentage);
typedef OfflineDataImporter = Future<void> Function(ImportProgress onProgress);
