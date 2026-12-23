import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/data/network/app_failure_mapper.dart';
import 'package:fpdart/fpdart.dart';
import 'package:schools/shared/models/school_executed_task_model.dart';

import '../../entities/school_details_entity.dart';
import '../../repository/school_details_repository.dart';

class SchoolDetailsUseCase {
  SchoolDetailsUseCase(this._repository, this._executedTaskFlow);

  final SchoolDetailsRepository _repository;

  final SchoolExecutedTaskFlow _executedTaskFlow;

  Future<Either<AppFailure, SchoolDetailsEntity?>> call(
      String schoolId) async {
    try {
      var schoolDetails = await _repository.fetchSchoolDetails(schoolId);
      return schoolDetails.map((value) {
        _executedTaskFlow.schoolDetailsEntity = value;
        return value;
      });
    } catch (e) {
      return Left(appFailureFrom(e));
    }
  }
}
