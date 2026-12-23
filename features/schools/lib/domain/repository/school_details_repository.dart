import 'package:app_core/core/data/network/app_failure.dart';
import 'package:fpdart/fpdart.dart';
import '../entities/school_details_entity.dart';

abstract class SchoolDetailsRepository {
  Future<Either<AppFailure, SchoolDetailsEntity?>> fetchSchoolDetails(String id);
  Future<Either<AppFailure, SchoolDetailsEntity>> addOrEditSchoolDetails(
      SchoolDetailsEntity schoolDetails);
}
