import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:schools/domain/repository/repository.dart';
import 'package:schools/domain/use_cases/use_cases.dart';
import 'package:schools/shared/models/school_executed_task_model.dart';
import 'package:schools/shared/params/school_params.dart';
import 'package:schools/shared/params/student_params.dart';

class MockSchoolRepository extends Mock implements SchoolRepository {}

class MockStudentsRepository extends Mock implements StudentsRepository {}

void main() {
  group('SchoolModifyUseCase', () {
    test(
        'propagates StateError instead of swallowing it when cached school is missing',
        () {
      final useCase =
          SchoolModifyUseCase(MockSchoolRepository(), SchoolExecutedTaskFlow());

      expect(
        useCase.call(
            SchoolParams('Updated', 'India', 'Delhi', 'missing-id'), false),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('StudentModifyUseCase', () {
    test(
        'propagates StateError instead of swallowing it when cached student is missing',
        () {
      final useCase = StudentModifyUseCase(
          MockStudentsRepository(), SchoolExecutedTaskFlow());

      expect(
        useCase.call(
            StudentParams('missing-id', '123', 'John', 'Texas', 'LKG'),
            false),
        throwsA(isA<StateError>()),
      );
    });
  });
}
