import 'dart:convert';

import 'package:app_core/core/data/db/db_handler.dart';
import 'package:app_core/core/data/db/pending_request_store.dart';
import 'package:app_core/core/data/models/queue_item/queue_item.dart';
import 'package:app_core/core/data/utils/db_constants.dart';
import 'package:flutter/services.dart';

class SqlitePendingRequestStore implements PendingRequestStore {
  final AppDatabase database;

  SqlitePendingRequestStore(this.database);

  static Future<void> createSchema(DatabaseSession database) async {
    final sql = await rootBundle
        .loadString('asset/queries/create_common_tables_queries.sql');
    for (final statement in sql.split(';')) {
      if (statement.trim().isNotEmpty) await database.execute(statement.trim());
    }
  }

  // Version 5 retains the existing schema. Add versioned migrations here.
  static Future<void> upgradeSchema(
      DatabaseSession database, int oldVersion, int newVersion) async {}

  @override
  Future<int> enqueue(QueueItem request) {
    final row = request.toJson();
    if (request.body != null) row['body'] = jsonEncode(request.body);
    row['queryParams'] = jsonEncode(request.queryParams);
    return database.insertData(DbConstants.queueItems, row,
        conflict: DatabaseConflict.replace);
  }

  @override
  Future<List<QueueItem>> readAll() async {
    final rows = await database.query(DbConstants.queueItems);
    return rows.map((row) {
      final json = Map<String, dynamic>.from(row);
      if (json['body'] is String) json['body'] = jsonDecode(json['body']);
      if (json['queryParams'] is String) {
        json['queryParams'] = jsonDecode(json['queryParams']);
      }
      return QueueItem.fromJson(json);
    }).toList();
  }

  @override
  Future<int> count() => database.countRows(DbConstants.queueItems);

  @override
  Future<int> delete(int queueId) => database.deleteRecord(
      tableName: DbConstants.queueItems,
      columnName: DbConstants.queueColumnName,
      value: queueId);

  @override
  Future<void> clear() async {
    await database.deleteTableData(DbConstants.queueItems);
  }
}
