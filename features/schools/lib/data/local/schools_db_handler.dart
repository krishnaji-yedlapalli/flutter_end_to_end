import 'package:app_core/analytics_exception_handler/custom_exception.dart';
import 'package:app_core/core/data/db/db_handler.dart';
import 'package:app_core/core/data/db/pending_request_store.dart';
import 'package:app_core/core/data/models/queue_item/queue_item.dart';
import 'package:app_core/core/data/urls.dart';
import 'package:app_core/core/data/utils/abstract_db_handler.dart';
import 'package:app_core/core/data/utils/db_constants.dart';
import 'package:app_core/core/data/utils/service_enums_typedef.dart';
import 'package:app_core/core/extensions/dio_request_extension.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

class SchoolsDbHandler extends DbHandler {
  SchoolsDbHandler(super.dbHandler, {required this.queue});

  final PendingRequestStore queue;

  Future<void> _enqueue(RequestOptions options) async {
    options.isFromQueueItem = true;
    await queue.enqueue(QueueItem(options.path, options.method,
        body: options.data,
        id: options.data is Map && options.data.keys.isNotEmpty
            ? options.data.keys.first
            : null,
        queryParams: options.queryParameters,
        priority: options.priority));
  }

  static Future<void> createSchema(DatabaseSession database) async {
    final sql = await rootBundle.loadString(
        'packages/schools/asset/queries/create_school_table_queries.sql');
    for (final statement in sql.split(';')) {
      if (statement.trim().isNotEmpty) await database.execute(statement.trim());
    }
  }

  // Version 5 retains the existing schema. Add versioned migrations here.
  static Future<void> upgradeSchema(
      DatabaseSession database, int oldVersion, int newVersion) async {}

  @override
  List<String> get supportedPaths =>
      [Urls.schools, Urls.schoolDetails, Urls.students];

  @override
  Future<Response> performCrudOperation(RequestOptions options) async {
    switch (requestType(options.method)) {
      case RequestType.get:
        return performGetOperation(options);
      case RequestType.post:
      case RequestType.patch:
      case RequestType.put:
        return performPatchOperation(options);
      case RequestType.delete:
        return performDeleteOperation(options);
      case RequestType.store:
        return performBulkLocalDataStoreOperation(options);
    }
  }

  @override
  Future<Response> performDeleteOperation(RequestOptions options) async {
    dynamic id;
    if (options.queryParameters.containsKey(DbConstants.idColumnName)) {
      id = options.queryParameters[DbConstants.idColumnName];
    } else {
      id = options.path.split('/').last.split('.').first;
    }

    String? dbName;

    if (options.path.contains(Urls.schools)) {
      dbName = SchoolDbConstants.schoolsTableName;
    } else if (options.path.contains(Urls.schoolDetails)) {
      dbName = SchoolDbConstants.schoolDetailsTableName;
    } else if (options.path.contains(Urls.students)) {
      dbName = SchoolDbConstants.studentsTableName;
    }

    if (dbName != null) {
      await dbHandler.deleteRecord(
          tableName: dbName, columnName: DbConstants.idColumnName, value: id);

      /// Storing the data locally
      if (!options.notRequiredToStoreInQueue) {
        await _enqueue(options);
      }
    } else {
      throw DioException(
          requestOptions: options,
          error: OfflineException(),
          type: DioExceptionType.unknown,
          message: DbConstants.notSupportedOfflineErrorMsg);
    }

    return Response(requestOptions: options, data: true, statusCode: 200);
  }

  @override
  Future<Response> performGetOperation(RequestOptions options) async {
    if (options.path.contains(Urls.schools)) {
      List<Map<String, Object?>> schools =
          await dbHandler.query(SchoolDbConstants.schoolsTableName);
      return Response(requestOptions: options, data: schools, statusCode: 200);
    } else if (options.path.contains(Urls.schoolDetails)) {
      List<Map<String, Object?>> schoolDetailsList = await dbHandler.query(
          SchoolDbConstants.schoolDetailsTableName,
          columnName: DbConstants.idColumnName,
          value: options.path.split('/').last.split('.').first);

      Map<String, dynamic>? schoolDetails = schoolDetailsList.isNotEmpty
          ? Map<String, dynamic>.from(schoolDetailsList.first)
          : null;
      schoolDetails?['hostelAvailability'] =
          schoolDetails['hostelAvailability'] == 1 ? true : false;

      return Response(
          requestOptions: options, data: schoolDetails, statusCode: 200);
    } else if (options.path.contains(Urls.students)) {
      var paths = options.path.split('/');
      if (paths.length >= 2 &&
          paths[paths.length - 2].contains(Urls.students)) {
        List<Map<String, Object?>> students = await dbHandler.query(
            SchoolDbConstants.studentsTableName,
            columnName: SchoolDbConstants.schoolIdColumnName,
            value: paths.last.split('.').first);
        return Response(
            requestOptions: options, data: students, statusCode: 200);
      } else {
        List<Map<String, Object?>> students = await dbHandler.query(
            SchoolDbConstants.studentsTableName,
            columnName: DbConstants.idColumnName,
            value: paths.last.split('.').first);
        return Response(
            requestOptions: options,
            data: students.isEmpty ? null : students.first,
            statusCode: 200);
      }
    }

    throw DioException(
        requestOptions: options,
        error: OfflineException(),
        type: DioExceptionType.unknown,
        message: DbConstants.notSupportedOfflineErrorMsg);
  }

  @override
  Future<Response> performPatchOperation(RequestOptions options) async {
    String? tableName;

    if (options.path.contains(Urls.schools)) {
      tableName = SchoolDbConstants.schoolsTableName;
      options.priority = 1;
    } else if (options.path.contains(Urls.schoolDetails)) {
      tableName = SchoolDbConstants.schoolDetailsTableName;
      options.priority = 2;
    } else if (options.path.contains(Urls.students)) {
      tableName = SchoolDbConstants.studentsTableName;
      options.priority = 3;
    }

    if (tableName != null) {
      var body = options.data[options.data.keys.first];
      await dbHandler.insertData(
          tableName, Map<String, Object?>.from(body as Map),
          conflict: DatabaseConflict.replace);

      if (!(options.notRequiredToStoreInQueue)) {
        await _enqueue(options);
      }
      return Response(
          requestOptions: options, data: options.data, statusCode: 200);
    }

    throw DioException(
        requestOptions: options,
        error: OfflineException(),
        type: DioExceptionType.unknown,
        message: DbConstants.notSupportedOfflineErrorMsg);
  }

  @override
  Future<Response> performPostOperation(RequestOptions options) {
    throw UnimplementedError();
  }

  @override
  Future<Response> performBulkLocalDataStoreOperation(
      RequestOptions options) async {
    String? tableName;

    if (options.path.contains(Urls.schools)) {
      tableName = SchoolDbConstants.schoolsTableName;
    } else if (options.path.contains(Urls.schoolDetails)) {
      tableName = SchoolDbConstants.schoolDetailsTableName;
    } else if (options.path.contains(Urls.students)) {
      tableName = SchoolDbConstants.studentsTableName;
    }

    if (tableName != null && options.data is Map) {
      List<Map<String, dynamic>> items = <Map<String, dynamic>>[];

      items = (options.data as Map<String, dynamic>)
          .entries
          .map<Map<String, dynamic>>((e) => e.value)
          .toList();

      if (tableName == Urls.students) {
        var innerList = <Map<String, dynamic>>[];
        for (var value in items) {
          innerList.addAll(
              value.entries.map<Map<String, dynamic>>((e) => e.value).toList());
        }
        items = innerList;
      }

      await dbHandler.transaction((database) async {
        await database.deleteTableData(tableName!);
        await database.insertBulkData(tableName!, items);
      });
      return Response(requestOptions: options, data: true, statusCode: 200);
    }

    throw DioException(
        requestOptions: options,
        error: OfflineException(),
        type: DioExceptionType.unknown,
        message: DbConstants.notSupportedOfflineErrorMsg);
  }

  @override
  Future<bool> deleteOutdatedData(int millisecondsSinceEpoch) async {
    for (final table in [
      SchoolDbConstants.schoolsTableName,
      SchoolDbConstants.schoolDetailsTableName,
      SchoolDbConstants.studentsTableName
    ]) {
      await dbHandler.deleteBefore(
          table, 'updatedDate', millisecondsSinceEpoch);
    }
    return true;
  }

  @override
  Future<bool> resetDataBase() async {
    return await dbHandler.clearAllTables();
  }
}
