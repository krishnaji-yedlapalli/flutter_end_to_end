import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/data/network/app_failure_mapper.dart';
import 'package:fpdart/fpdart.dart';
import 'package:schools/domain/entities/student_entity.dart';

import '../../../shared/models/school_executed_task_model.dart';
import '../../repository/students_repository.dart';

class DeleteStudentUseCase {
  DeleteStudentUseCase(this._repository, this._executedTask);

  final StudentsRepository _repository;

  final SchoolExecutedTaskFlow _executedTask;

  Future<Either<AppFailure, List<StudentEntity>>> call(
      {required String studentId, required String schoolId}) async {
    try {
      final result = await _repository.deleteStudent(studentId, schoolId);
      return result.map((_) {
        _executedTask.students.removeWhere((s) => s.id == studentId);
        return _executedTask.students;
      });
    } catch (e) {
            return Left(appFailureFrom(e));
    }
  }
}
