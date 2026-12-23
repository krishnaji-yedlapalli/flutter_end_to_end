import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/data/network/app_failure_mapper.dart';
import 'package:fpdart/fpdart.dart';

import '../../../shared/models/school_executed_task_model.dart';
import '../../entities/school_entity.dart';
import '../../repository/school_repository.dart';

class DeleteSchoolUseCase {
  DeleteSchoolUseCase(this._repository, this._executedTask);

  final SchoolRepository _repository;

  final SchoolExecutedTaskFlow _executedTask;

  Future<Either<AppFailure, List<SchoolEntity>>> call(String schoolId) async {
    try {
      final result = await _repository.deleteSchool(schoolId);
      return result.map((_) {
        _executedTask.schools.removeWhere((s) => s.id == schoolId);
        return _executedTask.schools;
      });
    } catch (e) {
            return Left(appFailureFrom(e));
    }
  }
}
