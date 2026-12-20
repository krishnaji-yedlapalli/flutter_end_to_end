typedef DatabaseRow = Map<String, Object?>;

enum DatabaseConflict { abort, replace }

/// Storage operations available to feature handlers and transactions.
abstract class DatabaseSession {
  Future<void> execute(String sql);
  Future<int> insertData(String table, DatabaseRow data,
      {DatabaseConflict conflict = DatabaseConflict.abort});
  Future<List<DatabaseRow>> query(String table,
      {String? columnName, Object? value});
  Future<int> countRows(String table);
  Future<int> deleteRecord(
      {required String tableName,
      required String columnName,
      required Object? value});
  Future<int> deleteBefore(String table, String column, int timestamp);
  Future<int> deleteTableData(String table);
  Future<List<Object?>> insertBulkData(String table, List<DatabaseRow> rows,
      {DatabaseConflict conflict = DatabaseConflict.abort,
      bool continueOnError = false});
}

abstract class AppDatabase extends DatabaseSession {
  Future<T> transaction<T>(Future<T> Function(DatabaseSession session) action);
  Future<bool> clearAllTables();
  Future<void> close();
}
