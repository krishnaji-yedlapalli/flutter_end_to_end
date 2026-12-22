import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/data/network/app_failure_mapper.dart';
import 'package:fpdart/fpdart.dart';
import 'package:app_offline/app_offline.dart';
import 'package:schools/domain/entities/entities.dart';
import 'package:schools/domain/repository/repository.dart';

import '../local/school_details_local_data_source.dart';
import '../local/schools_local_data_source.dart';
import '../local/students_local_data_source.dart';
import '../model/school_model.dart';
import '../remote/school_details_remote_data_source.dart';
import '../remote/schools_remote_data_source.dart';
import '../remote/students_remote_data_source.dart';

class SchoolsRepositoryImpl implements SchoolRepository {
  SchoolsRepositoryImpl(
      this._remote,
      this._local,
      this._detailsRemote,
      this._detailsLocal,
      this._studentsRemote,
      this._studentsLocal,
      this._coordinator);

  final SchoolsRemoteDataSource _remote;
  final SchoolsLocalDataSource _local;
  final SchoolDetailsRemoteDataSource _detailsRemote;
  final SchoolDetailsLocalDataSource _detailsLocal;
  final StudentsRemoteDataSource _studentsRemote;
  final StudentsLocalDataSource _studentsLocal;
  final OfflineCoordinator _coordinator;

  @override
  Future<Either<AppFailure, SchoolEntity>> createOrEditSchool(SchoolEntity school) async {
    try {
    final model = SchoolModel.fromEntity(school);
    final saved = await _coordinator.write<SchoolModel>(
      feature: 'schools',
      entity: 'school',
      entityId: model.id,
      payload: model.toJson(),
      priority: 11,
      remote: () => _remote.upsertSchool(model),
      local: () async {
        await _local.upsert(model);
        return model;
      },
    );
    return Right(saved.toSchoolEntity());
    } catch (error) {
      return Left(appFailureFrom(error));
    }
  }

  @override
  Future<Either<AppFailure, List<SchoolEntity>>> fetchSchools() async {
    try {
    final models = await _coordinator.read<List<SchoolModel>>(
        feature: 'schools', remote: _remote.fetchSchools, local: _local.getAll);
    return Right(models.map((model) => model.toSchoolEntity()).toList());
    } catch (error) {
      return Left(appFailureFrom(error));
    }
  }

  @override
  Future<Either<AppFailure, bool>> deleteSchool(String schoolId) async {
    try {
    await _coordinator.delete(
      feature: 'schools',
      entity: 'schoolStudents',
      entityId: schoolId,
      priority: 21,
      remote: () => _studentsRemote.deleteAll(schoolId),
      local: () => _studentsLocal.deleteBySchoolId(schoolId),
    );
    await _coordinator.delete(
      feature: 'schools',
      entity: 'schoolDetails',
      entityId: schoolId,
      priority: 22,
      remote: () => _detailsRemote.delete(schoolId),
      local: () => _detailsLocal.delete(schoolId),
    );
    await _coordinator.delete(
      feature: 'schools',
      entity: 'school',
      entityId: schoolId,
      priority: 23,
      remote: () => _remote.deleteSchool(schoolId),
      local: () => _local.delete(schoolId),
    );
    return const Right(true);
    } catch (error) {
      return Left(appFailureFrom(error));
    }
  }
}
