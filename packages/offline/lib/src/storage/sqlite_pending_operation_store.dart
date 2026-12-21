import 'package:sqflite/sqflite.dart';

import '../models/sync_operation.dart';
import 'pending_operation_store.dart';
import 'sqlite_database.dart';

class SqlitePendingOperationStore implements PendingOperationStore {
  SqlitePendingOperationStore(this._database);
  final LazyAppDatabase _database;

  static Future<SqliteDatabase> openDatabase({
    DatabaseFactory? factory,
    String? path,
  }) =>
      SqliteDatabase.open(
        name: 'offline',
        version: 1,
        factory: factory,
        path: path,
        onCreate: (database) async {
          await database.execute('''
CREATE TABLE pending_operations (
 id INTEGER PRIMARY KEY AUTOINCREMENT,
 featureId TEXT NOT NULL, entity TEXT NOT NULL, entityId TEXT NOT NULL,
 type TEXT NOT NULL, payload TEXT, context TEXT,
 priority INTEGER NOT NULL DEFAULT 0, attempts INTEGER NOT NULL DEFAULT 0,
 status TEXT NOT NULL DEFAULT 'pending', lastError TEXT,
 createdAt INTEGER NOT NULL, nextAttemptAt INTEGER
)''');
          await database.execute('''
CREATE INDEX idx_pending_operations_order
ON pending_operations (status, priority, id)''');
        },
      );

  Future<Database> get _raw async =>
      (await _database.database as SqliteDatabase).rawDatabase;

  @override
  Future<int> enqueue(SyncOperation operation) async {
    final database = await _raw;
    return database.transaction((transaction) async {
      await transaction.delete('pending_operations',
          where: 'featureId = ? AND entity = ? AND entityId = ?',
          whereArgs: [
            operation.featureId,
            operation.entity,
            operation.entityId
          ]);
      return transaction.insert('pending_operations', operation.toMap());
    });
  }

  @override
  Future<List<SyncOperation>> readDue(DateTime now) async {
    final rows = await (await _raw).query('pending_operations',
        where: 'status = ? AND (nextAttemptAt IS NULL OR nextAttemptAt <= ?)',
        whereArgs: ['pending', now.millisecondsSinceEpoch],
        orderBy: 'priority ASC, id ASC');
    return rows.map(SyncOperation.fromMap).toList();
  }

  @override
  Future<List<SyncOperation>> operations({SyncOperationStatus? status}) async {
    final rows = await (await _raw).query('pending_operations',
        where: status == null ? null : 'status = ?',
        whereArgs: status == null ? null : [status.name],
        orderBy: 'priority ASC, id ASC');
    return rows.map(SyncOperation.fromMap).toList();
  }

  @override
  Future<int> count(SyncOperationStatus status) async {
    final rows = await (await _raw).rawQuery(
        'SELECT COUNT(*) AS count FROM pending_operations WHERE status = ?',
        [status.name]);
    return rows.single['count'] as int;
  }

  @override
  Future<void> markAttempt(
      int id, int attempts, DateTime nextAttemptAt, String error) async {
    await (await _raw).update(
        'pending_operations',
        {
          'attempts': attempts,
          'nextAttemptAt': nextAttemptAt.millisecondsSinceEpoch,
          'lastError': error
        },
        where: 'id = ?',
        whereArgs: [id]);
  }

  @override
  Future<void> markFailed(int id, int attempts, String error) async {
    await (await _raw).update(
        'pending_operations',
        {
          'attempts': attempts,
          'status': 'failed',
          'nextAttemptAt': null,
          'lastError': error
        },
        where: 'id = ?',
        whereArgs: [id]);
  }

  @override
  Future<void> retry({int? operationId}) async {
    await (await _raw).update(
        'pending_operations',
        {
          'attempts': 0,
          'status': 'pending',
          'nextAttemptAt': null,
          'lastError': null
        },
        where: operationId == null ? 'status = ?' : 'id = ?',
        whereArgs: [operationId ?? 'failed']);
  }

  @override
  Future<void> delete(int id) async {
    await (await _raw)
        .delete('pending_operations', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> deleteByFeature(String featureId) async {
    await (await _raw).delete('pending_operations',
        where: 'featureId = ?', whereArgs: [featureId]);
  }
}
