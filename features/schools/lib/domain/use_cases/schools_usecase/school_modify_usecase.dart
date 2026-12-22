import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/data/network/app_failure_mapper.dart';
import 'package:app_core/core/mixins/helper_methods.dart';
import 'package:fpdart/fpdart.dart';

import '../../../shared/models/school_executed_task_model.dart';
import '../../../shared/params/school_params.dart';
import '../../entities/school_entity.dart';
import '../../repository/school_repository.dart';

class SchoolModifyUseCase {
  SchoolModifyUseCase(this._repository, this._executedTask);

  final SchoolRepository _repository;

  final SchoolExecutedTaskFlow _executedTask;

  Future<Either<AppFailure, List<SchoolEntity>>> call(
      SchoolParams params, bool isCreateSchool) async {
    try {
      return isCreateSchool ? await createSchool(params) : await updateSchool(params);
    } catch (e) {
      return Left(appFailureFrom(e));
    }
  }

  Future<Either<AppFailure, List<SchoolEntity>>> createSchool(SchoolParams params) async {
    var school = SchoolEntity(
        params.schoolName,
        params.country,
        params.location,

        /// Adding unique id
        HelperMethods.uuid,

        /// created date
        DateTime.now().millisecondsSinceEpoch);

    var createdSchool = await _repository.createOrEditSchool(school);

    return createdSchool.map((value) {
      _executedTask.schools.add(value);
      return _executedTask.schools;
    });
  }

  Future<Either<AppFailure, List<SchoolEntity>>> updateSchool(SchoolParams params) async {
    var school =
        _executedTask.schools.firstWhere((school) => school.id == params.id);

    school = school.copyWith(
        schoolName: params.schoolName,
        country: params.country,
        location: params.location,
        updatedDate: DateTime.now().millisecondsSinceEpoch);

    var updatedSchool = await _repository.createOrEditSchool(school);

    return updatedSchool.map((value) {
      _executedTask.schools = _executedTask.schools
          .map((s) => s.id == school.id ? value : s).toList();
      return _executedTask.schools;
    });
  }
}
