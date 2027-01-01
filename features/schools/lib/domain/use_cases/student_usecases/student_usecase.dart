import 'package:app_core/core/data/network/app_failure.dart';
import 'package:fpdart/fpdart.dart';
import 'package:schools/domain/entities/student_entity.dart';

import '../../repository/students_repository.dart';

class StudentUseCase {
  StudentUseCase(this._repository);

  final StudentsRepository _repository;

  Future<Either<AppFailure, StudentEntity?>> call(
      String studentId, String schoolId) async {
    return _repository.fetchStudent(studentId, schoolId);
  }
}
