import 'package:app_core/analytics_exception_handler/custom_exception.dart';
import 'package:app_core/analytics_exception_handler/error_reporting.dart';
import 'package:app_core/analytics_exception_handler/exception_handler.dart';
import 'package:app_core/core/data/db/db_config_repository.dart';
import 'package:app_core/core/data/db/db_handler_registry.dart';
import 'package:app_core/core/data/db/offline_data_importer.dart';
import 'package:app_core/core/data/db/pending_request_store.dart';
import 'package:app_core/core/data/network/network_client.dart';
import 'package:app_core/core/data/utils/db_constants.dart';
import 'package:app_core/core/data/utils/service_enums_typedef.dart';
import 'package:app_core/core/mixins/helper_methods.dart';
import 'package:app_core/core/routing/routing_exports.dart';
import 'package:app_core/core/utils/enums_type_def.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:rxdart/subjects.dart';

abstract class OfflineHandler {
  final DbHandlerRegistry _registry;
  final DbConfigRepository _dbConfig;
  final PendingRequestStore queue;
  final NetworkClient Function() networkClient;

  OfflineHandler({
    required DbHandlerRegistry registry,
    required DbConfigRepository config,
    required this.queue,
    required this.networkClient,
    OfflineDataImporter? importer,
  })  : _registry = registry,
        _dbConfig = config,
        _importer = importer;

  final OfflineDataImporter? _importer;

  DbHandlerRegistry get registry => _registry;
  DbConfigRepository get config => _dbConfig;
  OfflineDataImporter? get importer => _importer;

  bool get canImportOfflineData => _importer != null;

  var queueItemsCount = BehaviorSubject<int>.seeded(0);
  var dumpingOfflineDataStatus =
      BehaviorSubject<OfflineDumpingStatus>.seeded(null);

  /// Handle the request which is from the interceptor
  Future<void> handleRequest(RequestOptions options, dynamic handler) async {
    String path = options.path;

    try {
      var dbHandler = _registry.findHandler(path);
      if (dbHandler != null) {
        handler.resolve(await dbHandler.performCrudOperation(options));
      } else {
        handler.reject(DioException(
            requestOptions: options,
            type: DioExceptionType.unknown,
            error: OfflineException(),
            message: DbConstants.notSupportedOfflineErrorMsg));
      }
    } catch (e, s) {
      if (e is DioException) {
        handler.reject(e);
      } else {
        handler.reject(DioException(
            requestOptions: options,
            type: DioExceptionType.unknown,
            message: DbConstants.failedToProcessInOfflineErrorMsg,
            error: OfflineException(error: e, stackTrace: s)));
      }
    } finally {
      await updateQueueItemsCount();
    }
  }

  /// Store data locally without resolving the handler (used for online+offline mode)
  Future<void> storeLocally(RequestOptions options) async {
    try {
      var dbHandler = _registry.findHandler(options.path);
      if (dbHandler != null) {
        await dbHandler.performCrudOperation(options);
      }
    } catch (e, s) {
      ReportError.errorLog(e, s);
    }
  }

  /// Uploading the queue data to the server
  Future<bool> syncData() async {
    var status = false;

    /// checking whether queue data is present or not
    if (await updateQueueItemsCount() <= 0) return status;

    final queueItems = await queue.readAll();

    /// Sorting the queue items based on the priority order
    queueItems.sort(
      (a, b) {
        if (a.queueId == -1 || a.queueId! > b.queueId!) return 1;
        return -1;
      },
    );

    NavigationKeys.navigatorKey.currentContext?.loaderOverlay.show();

    /// Uploading the queue items one by one to the server
    for (var queueItem in queueItems) {
      if (_registry.findHandler(queueItem.path) == null) continue;
      var requestType = HelperMethods.enumFromString(
          RequestType.values, queueItem.methodType.toLowerCase());

      try {
        final result = await networkClient().makeRequest(
            url: queueItem.path,
            method: requestType ?? RequestType.get,
            body: queueItem.body,
            queryParameters: queueItem.queryParams,
            extras: {DbConstants.isFromQueue: true});

        if (result.isLeft()) continue;
        status = true;

        /// Deleting item from queue table
        if (queueItem.queueId != null) {
          await queue.delete(queueItem.queueId!);
        }

        /// Deleting items from offline db
        if (_dbConfig.state.deleteOfflineDataOnceSuccess) {
          var handler = _registry.findHandler(queueItem.path);
          if (handler != null) {
            await handler.performCrudOperation(RequestOptions(
                path: queueItem.path,
                method: RequestType.delete.name,
                queryParameters: {
                  DbConstants.idColumnName: queueItem.id.toString()
                },
                extra: {
                  DbConstants.notRequiredToStoreInQueue: true
                }));
          }
        }
      } catch (e, s) {
        ExceptionHandler().handleException(e, s);
      } finally {
        updateQueueItemsCount();
        NavigationKeys.navigatorKey.currentContext?.loaderOverlay.hide();
      }
    }

    return status;
  }

  Future<bool> dumpOfflineData() async {
    final importer = _importer;
    if (importer == null || dumpingOfflineDataStatus.value != null) {
      return false;
    }

    void report(String title, int percentage) {
      dumpingOfflineDataStatus.add((title: title, percentage: percentage));
    }

    try {
      report('Checking for pending sync data', 0);
      if (await updateQueueItemsCount() > 0) await syncData();
      await importer(report);
      report('Offline data imported', 100);
      return true;
    } catch (error, stackTrace) {
      ReportError.errorLog(error, stackTrace);
      report('Offline data import failed',
          dumpingOfflineDataStatus.value?.percentage ?? 0);
      return false;
    } finally {
      await Future<void>.delayed(const Duration(seconds: 1));
      dumpingOfflineDataStatus.add(null);
    }
  }

  /// Update the Queue item count in UI
  Future<int> updateQueueItemsCount() async {
    var count = 0;
    try {
      count = await queue.count();
      queueItemsCount.add(count);
    } catch (e, s) {
      ReportError.errorLog(e, s);
    } finally {
      deleteOutDatedData();
    }
    return count;
  }

  Future<void> deleteOutDatedData() async {
    var config = _dbConfig.state;
    if (config.isOutDatedDataNeedsToBeDeleted &&
        (config.lastDeletedOutDataDate == null ||
            DateTime.now().difference(config.lastDeletedOutDataDate!).inDays >
                config.howLongDataShouldPersist)) {
      var date = DateTime.now()
          .subtract(Duration(days: config.howLongDataShouldPersist))
          .millisecondsSinceEpoch;

      /// Delete outdated data from all registered handlers
      for (var handler in _registry.allHandlers) {
        await handler.deleteOutdatedData(date);
      }

      await _dbConfig.persistLastDeletedDate(DateTime.now());
      debugPrint('Deleted outdated data');
    }
  }

  Future<void> dispose() async {
    await queueItemsCount.close();
    await dumpingOfflineDataStatus.close();
  }

  /// Erase all database data
  Future<void> eraseAllDatabaseData() async {
    for (var handler in _registry.allHandlers) {
      await handler.resetDataBase();
    }
    await queue.clear();
    debugPrint('Erased all the data');
  }
}
