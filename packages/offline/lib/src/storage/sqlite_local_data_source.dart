import 'database.dart';
import 'sqlite_database.dart';

abstract class SqliteLocalDataSource<T> {
  SqliteLocalDataSource(this._database,
      {required this.table,
      this.idColumn = 'id',
      this.updatedColumn = 'updatedDate'});

  final LazyAppDatabase _database;
  final String table;
  final String idColumn;
  final String updatedColumn;

  DatabaseRow toRow(T model);
  T fromRow(DatabaseRow row);

  Future<void> upsert(T model) async {
    await (await _database.database)
        .insertData(table, toRow(model), conflict: DatabaseConflict.replace);
  }

  Future<List<T>> getAll() async =>
      (await (await _database.database).query(table)).map(fromRow).toList();

  Future<T?> getById(String id) async {
    final rows = await (await _database.database)
        .query(table, columnName: idColumn, value: id);
    return rows.isEmpty ? null : fromRow(rows.first);
  }

  Future<List<T>> getWhere(String column, Object? value) async =>
      (await (await _database.database)
              .query(table, columnName: column, value: value))
          .map(fromRow)
          .toList();

  Future<void> delete(String id) async {
    await (await _database.database)
        .deleteRecord(tableName: table, columnName: idColumn, value: id);
  }

  Future<void> deleteWhere(String column, Object? value) async {
    await (await _database.database)
        .deleteRecord(tableName: table, columnName: column, value: value);
  }

  Future<void> replaceAll(List<T> models) async {
    await (await _database.database).transaction((session) async {
      await session.deleteTableData(table);
      await session.insertBulkData(table, models.map(toRow).toList(),
          conflict: DatabaseConflict.replace);
    });
  }

  Future<int> deleteBefore(int cutoffMillis) async => (await _database.database)
      .deleteBefore(table, updatedColumn, cutoffMillis);

  Future<void> clear() async {
    await (await _database.database).deleteTableData(table);
  }
}
