import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/data/network/app_failure_mapper.dart';
import 'package:app_core/core/mixins/helper_methods.dart';
import 'package:fpdart/fpdart.dart';
import 'package:schools/domain/entities/student_entity.dart';

import '../../../shared/models/school_executed_task_model.dart';
import '../../../shared/params/student_params.dart';
import '../../repository/students_repository.dart';

class StudentModifyUseCase {
  StudentModifyUseCase(this._repository, this._executedTask);

  final StudentsRepository _repository;

  final SchoolExecutedTaskFlow _executedTask;

  Future<Either<AppFailure, List<StudentEntity>>> call(
      StudentParams params, bool isCreate) async {
    try {
      return isCreate ? await createStudent(params) : await updateStudent(params);
    } catch (e) {
            return Left(appFailureFrom(e));
    }
  }

  Future<Either<AppFailure, List<StudentEntity>>> createStudent(StudentParams params) async {
    var student = StudentEntity(
      id: HelperMethods.uuid,
      schoolId: params.schoolId,
      studentName: params.studentName,
      studentLocation: params.studentLocation,
      standard: params.standard,
      createdDate: DateTime.now().millisecondsSinceEpoch,
    );

    final result = await _repository.createOrEditStudent(student);
    return result.map((value) {
      _executedTask.students.add(value);
      return _executedTask.students;
    });
  }

  Future<Either<AppFailure, List<StudentEntity>>> updateStudent(StudentParams params) async {
    var student =
        _executedTask.students.firstWhere((student) => student.id == params.id);

    student = student.copyWith(
        studentName: params.studentName,
        studentLocation: params.studentLocation,
        standard: params.standard,
        updatedDate: DateTime.now().millisecondsSinceEpoch);

    final result = await _repository.createOrEditStudent(student);
    return result.map((value) {
      _executedTask.students = _executedTask.students
          .map((s) => s.id == value.id ? value : s).toList();
      return _executedTask.students;
    });
  }
}
