import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/data/network/app_failure_mapper.dart';
import 'package:fpdart/fpdart.dart';

import '../../../shared/models/school_executed_task_model.dart';
import '../../entities/school_entity.dart';
import '../../repository/school_repository.dart';

class SchoolsUseCase {
  SchoolsUseCase(this._repository, this._executedTask);

  final SchoolRepository _repository;

  final SchoolExecutedTaskFlow _executedTask;

  Future<Either<AppFailure, List<SchoolEntity>>> call() async {
    try {
      var schools = await _repository.fetchSchools();
      return schools.map((value) {
        _executedTask.schools = value;
        return value;
      });
    } catch (e) {
      return Left(appFailureFrom(e));
    }
  }
}
