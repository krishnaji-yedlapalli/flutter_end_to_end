import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/data/network/app_failure_mapper.dart';
import 'package:fpdart/fpdart.dart';
import 'package:schools/domain/entities/student_entity.dart';

import '../../repository/students_repository.dart';

class StudentUseCase {
  StudentUseCase(this._repository);

  final StudentsRepository _repository;

  Future<Either<AppFailure, StudentEntity?>> call(
      String studentId, String schoolId) async {
    try {
      var student = await _repository.fetchStudent(studentId, schoolId);
      return student;
    } catch (e) {
      return Left(appFailureFrom(e));
    }
  }
}
