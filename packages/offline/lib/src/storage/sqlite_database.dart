import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'database.dart';
import 'database_factory_stub.dart'
    if (dart.library.ffi) 'database_factory_io.dart' as platform;

typedef SchemaCreation = Future<void> Function(DatabaseSession database);
typedef SchemaMigration = Future<void> Function(
    DatabaseSession database, int oldVersion, int newVersion);

class SqliteDatabase extends _SqliteSession implements AppDatabase {
  SqliteDatabase._(this._database) : super(_database);
  final Database _database;
  Database get rawDatabase => _database;

  static Future<SqliteDatabase> open({
    required String name,
    required int version,
    required SchemaCreation onCreate,
    SchemaMigration? onUpgrade,
    DatabaseFactory? factory,
    String? path,
  }) async {
    final selectedFactory = factory ?? platform.offlineDatabaseFactory;
    final selectedPath =
        path ?? join(await selectedFactory.getDatabasesPath(), '$name.db');
    final database = await selectedFactory.openDatabase(
      selectedPath,
      options: OpenDatabaseOptions(
        version: version,
        onCreate: (db, _) => onCreate(_SqliteSession(db)),
        onUpgrade: onUpgrade == null
            ? null
            : (db, oldVersion, newVersion) =>
                onUpgrade(_SqliteSession(db), oldVersion, newVersion),
      ),
    );
    return SqliteDatabase._(database);
  }

  @override
  Future<T> transaction<T>(Future<T> Function(DatabaseSession) action) =>
      _database
          .transaction((transaction) => action(_SqliteSession(transaction)));

  @override
  Future<bool> clearAllTables() async {
    await _database.transaction((transaction) async {
      final tables = await transaction.rawQuery(
          "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' AND name != 'android_metadata'");
      for (final table in tables) {
        await transaction.delete(_identifier(table['name'] as String));
      }
    });
    return true;
  }

  @override
  Future<void> close() => _database.close();
}

class LazyAppDatabase {
  LazyAppDatabase(this._open);
  final Future<AppDatabase> Function() _open;
  Future<AppDatabase>? _database;

  Future<AppDatabase> get database => _database ??= _open();
}

String _identifier(String value) => '"${value.replaceAll('"', '""')}"';

class _SqliteSession implements DatabaseSession {
  _SqliteSession(this._executor);
  final DatabaseExecutor _executor;

  ConflictAlgorithm _conflict(DatabaseConflict conflict) =>
      conflict == DatabaseConflict.replace
          ? ConflictAlgorithm.replace
          : ConflictAlgorithm.abort;

  @override
  Future<void> execute(String sql) => _executor.execute(sql);

  @override
  Future<int> insertData(String table, DatabaseRow data,
          {DatabaseConflict conflict = DatabaseConflict.abort}) =>
      _executor.insert(_identifier(table), data,
          conflictAlgorithm: _conflict(conflict));

  @override
  Future<List<DatabaseRow>> query(String table,
          {String? columnName, Object? value}) =>
      _executor.query(_identifier(table),
          where: columnName == null ? null : '${_identifier(columnName)} = ?',
          whereArgs: columnName == null ? null : [value]);

  @override
  Future<int> countRows(String table) async {
    final rows = await _executor
        .rawQuery('SELECT COUNT(*) AS count FROM ${_identifier(table)}');
    return rows.single['count'] as int;
  }

  @override
  Future<int> deleteRecord(
          {required String tableName,
          required String columnName,
          required Object? value}) =>
      _executor.delete(_identifier(tableName),
          where: '${_identifier(columnName)} = ?', whereArgs: [value]);

  @override
  Future<int> deleteBefore(String table, String column, int timestamp) =>
      _executor.delete(_identifier(table),
          where: '${_identifier(column)} < ?', whereArgs: [timestamp]);

  @override
  Future<int> deleteTableData(String table) =>
      _executor.delete(_identifier(table));

  @override
  Future<List<Object?>> insertBulkData(String table, List<DatabaseRow> rows,
      {DatabaseConflict conflict = DatabaseConflict.abort,
      bool continueOnError = false}) async {
    final batch = _executor.batch();
    for (final row in rows) {
      batch.insert(_identifier(table), row,
          conflictAlgorithm: _conflict(conflict));
    }
    return batch.commit(continueOnError: continueOnError);
  }
}
