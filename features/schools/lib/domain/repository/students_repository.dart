import 'package:app_core/core/data/network/app_failure.dart';
import 'package:fpdart/fpdart.dart';
import 'package:schools/domain/entities/student_entity.dart';

abstract class StudentsRepository {
  Future<Either<AppFailure, StudentEntity?>> fetchStudent(String studentId, String schoolId);
  Future<Either<AppFailure, List<StudentEntity>>> fetchStudents(String schoolId);
  Future<Either<AppFailure, StudentEntity>> createOrEditStudent(StudentEntity student);
  Future<Either<AppFailure, bool>> deleteStudent(String studentId, String schoolId);
}
