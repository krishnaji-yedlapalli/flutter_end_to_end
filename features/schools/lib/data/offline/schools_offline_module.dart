import 'package:app_core/core/data/network/network_client.dart';
import 'package:app_core/core/session/main_session.dart';
import 'package:app_offline/app_offline.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import '../../core/network/schools_network_module.dart';

import '../local/school_details_local_data_source.dart';
import '../local/schools_archive_importer.dart';
import '../local/schools_local_data_source.dart';
import '../local/students_local_data_source.dart';
import '../model/school_details_model.dart';
import '../model/school_model.dart';
import '../model/student_model.dart';
import '../remote/school_details_remote_data_source.dart';
import '../remote/schools_remote_data_source.dart';
import '../remote/students_remote_data_source.dart';

class SchoolsOfflineModule {
  static const clientName = 'schools';

  void register(OfflineManager manager) {
    final injector = GetIt.I;
    if (!injector.isRegistered<LazyAppDatabase>(instanceName: 'schools')) {
      injector.registerSingleton<LazyAppDatabase>(
        LazyAppDatabase(() => SqliteDatabase.open(
              name: 'school',
              version: 5,
              onCreate: (database) async {
                final sql = await rootBundle.loadString(
                    'packages/schools/asset/queries/create_school_table_queries.sql');
                for (final statement in sql.split(';')) {
                  if (statement.trim().isNotEmpty) {
                    await database.execute(statement.trim());
                  }
                }
              },
            )),
        instanceName: 'schools',
      );
    }
    final database = injector<LazyAppDatabase>(instanceName: 'schools');
    injector.registerLazySingleton<SchoolsLocalDataSource>(
        () => SchoolsLocalDataSource(database));
    injector.registerLazySingleton<SchoolDetailsLocalDataSource>(
        () => SchoolDetailsLocalDataSource(database));
    injector.registerLazySingleton<StudentsLocalDataSource>(
        () => StudentsLocalDataSource(database));
    injector.registerLazySingleton<NetworkClient>(
      () => SchoolsNetworkModule.build(
          sessionInterceptors: injector<MainSession>().interceptors),
      instanceName: clientName,
      dispose: (client) => client.dispose(),
    );
    NetworkClient client() => injector<NetworkClient>(instanceName: clientName);
    injector.registerLazySingleton<SchoolsRemoteDataSource>(
        () => SchoolsRemoteDataSource(client()));
    injector.registerLazySingleton<SchoolDetailsRemoteDataSource>(
        () => SchoolDetailsRemoteDataSource(client()));
    injector.registerLazySingleton<StudentsRemoteDataSource>(
        () => StudentsRemoteDataSource(client()));

    final schools = injector<SchoolsLocalDataSource>();
    final details = injector<SchoolDetailsLocalDataSource>();
    final students = injector<StudentsLocalDataSource>();
    manager.registerFeature(OfflineFeature(
      id: 'schools',
      handlers: {
        'school': _Handler((op) async {
          final remote = injector<SchoolsRemoteDataSource>();
          if (op.type == SyncOperationType.delete) {
            await remote.deleteSchool(op.entityId);
          } else {
            await remote.upsertSchool(SchoolModel.fromJson(op.payload!));
          }
        }),
        'schoolDetails': _Handler((op) async {
          final remote = injector<SchoolDetailsRemoteDataSource>();
          if (op.type == SyncOperationType.delete) {
            await remote.delete(op.entityId);
          } else {
            await remote.upsert(SchoolDetailsModel.fromJson(op.payload!));
          }
        }),
        'student': _Handler((op) async {
          final remote = injector<StudentsRemoteDataSource>();
          if (op.type == SyncOperationType.delete) {
            await remote.delete(op.entityId, op.context!['schoolId'] as String);
          } else {
            await remote.upsert(StudentModel.fromJson(op.payload!));
          }
        }),
        'schoolStudents': _Handler((op) =>
            injector<StudentsRemoteDataSource>().deleteAll(op.entityId)),
      },
      deleteOutdated: (cutoff) async {
        await schools.deleteBefore(cutoff);
        await details.deleteBefore(cutoff);
        await students.deleteBefore(cutoff);
      },
      reset: () async {
        await schools.clear();
        await details.clear();
        await students.clear();
      },
      onSynced: (op) async {
        switch (op.entity) {
          case 'school':
            await schools.delete(op.entityId);
          case 'schoolDetails':
            await details.delete(op.entityId);
          case 'student':
            await students.delete(op.entityId);
        }
      },
      seeder: SchoolsArchiveImporter(database).importData,
    ));
  }
}

class _Handler implements SyncHandler {
  _Handler(this._push);
  final Future<void> Function(SyncOperation) _push;
  @override
  Future<void> push(SyncOperation operation) => _push(operation);
}
