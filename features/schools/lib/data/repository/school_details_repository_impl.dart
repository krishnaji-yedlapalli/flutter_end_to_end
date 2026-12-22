import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/data/network/app_failure_mapper.dart';
import 'package:fpdart/fpdart.dart';
import 'package:app_offline/app_offline.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repository/repository.dart';
import '../local/school_details_local_data_source.dart';
import '../model/school_details_model.dart';
import '../remote/school_details_remote_data_source.dart';

class SchoolsDetailsRepositoryImpl implements SchoolDetailsRepository {
  SchoolsDetailsRepositoryImpl(this._remote, this._local, this._coordinator);
  final SchoolDetailsRemoteDataSource _remote;
  final SchoolDetailsLocalDataSource _local;
  final OfflineCoordinator _coordinator;

  @override
  Future<Either<AppFailure, SchoolDetailsEntity?>> fetchSchoolDetails(String id) async {
    try {
    final model = await _coordinator.read<SchoolDetailsModel?>(
      feature: 'schools',
      remote: () => _remote.fetch(id),
      local: () => _local.getById(id),
    );
    return Right(model?.toEntity());
    } catch (error) {
      return Left(appFailureFrom(error));
    }
  }

  @override
  Future<Either<AppFailure, SchoolDetailsEntity>> addOrEditSchoolDetails(
      SchoolDetailsEntity schoolDetails) async {
    try {
    final model = SchoolDetailsModel.fromEntity(schoolDetails);
    final saved = await _coordinator.write<SchoolDetailsModel>(
      feature: 'schools',
      entity: 'schoolDetails',
      entityId: model.id,
      payload: model.toJson(),
      priority: 12,
      remote: () => _remote.upsert(model),
      local: () async {
        await _local.upsert(model);
        return model;
      },
    );
    return Right(saved.toEntity());
    } catch (error) {
      return Left(appFailureFrom(error));
    }
  }
}
