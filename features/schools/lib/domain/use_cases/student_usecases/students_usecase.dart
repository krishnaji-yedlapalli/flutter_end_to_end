import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/data/network/app_failure_mapper.dart';
import 'package:fpdart/fpdart.dart';
import 'package:schools/domain/entities/student_entity.dart';

import '../../../shared/models/school_executed_task_model.dart';
import '../../repository/students_repository.dart';

class StudentsUseCase {
  StudentsUseCase(this._repository, this._executedTask);

  final StudentsRepository _repository;

  final SchoolExecutedTaskFlow _executedTask;

  Future<Either<AppFailure, List<StudentEntity>>> call(
      String schoolId) async {
    try {
      var students = await _repository.fetchStudents(schoolId);
      return students.map((value) {
        _executedTask.students = value;
        return value;
      });
    } catch (e) {
      return Left(appFailureFrom(e));
    }
  }
}
