import 'package:app_core/core/data/network/app_failure.dart';
import 'package:fpdart/fpdart.dart';
import 'package:schools/domain/entities/school_entity.dart';

abstract class SchoolRepository {
  Future<Either<AppFailure, List<SchoolEntity>>> fetchSchools();
  Future<Either<AppFailure, SchoolEntity>> createOrEditSchool(SchoolEntity school);
  Future<Either<AppFailure, bool>> deleteSchool(String schoolId);
}
