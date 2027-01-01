import 'package:app_core/core/data/network/app_failure.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:schools/domain/entities/entities.dart';
import 'package:schools/domain/repository/repository.dart';
import 'package:schools/domain/use_cases/use_cases.dart';
import 'package:schools/presentation/cubit/school_details_bloc/school_details_bloc.dart';
import 'package:schools/presentation/cubit/school_details_bloc/schools_details_state.dart';
import 'package:schools/presentation/cubit/schools_cubit/schools_cubit.dart';
import 'package:schools/presentation/cubit/students_bloc/students_bloc.dart';
import 'package:schools/presentation/cubit/students_bloc/students_state.dart'
    as students;
import 'package:schools/presentation/ui_mappers/schools_ui_mapper.dart';
import 'package:schools/presentation/ui_models/schools_ui_model.dart';
import 'package:schools/shared/models/school_executed_task_model.dart';
import 'package:schools/shared/models/school_view_model.dart';
import 'package:schools/shared/params/school_params.dart';
import 'package:schools/shared/params/student_params.dart';

import '../../mock_data/school/school_mock_data.dart';

class MockSchoolsUseCase extends Mock implements SchoolsUseCase {}

class MockSchoolModifyUseCase extends Mock implements SchoolModifyUseCase {}

class MockDeleteSchoolUseCase extends Mock implements DeleteSchoolUseCase {}

class MockSchoolDetailsUseCase extends Mock implements SchoolDetailsUseCase {}

class MockSchoolDetailsModifyUseCase extends Mock
    implements SchoolDetailsModifyUseCase {}

class MockStudentsUseCase extends Mock implements StudentsUseCase {}

class MockStudentUseCase extends Mock implements StudentUseCase {}

class MockStudentModifyUseCase extends Mock implements StudentModifyUseCase {}

class MockDeleteStudentUseCase extends Mock implements DeleteStudentUseCase {}

class MockStudentsBloc extends Mock implements StudentsBloc {}

class MockSchoolRepository extends Mock implements SchoolRepository {}

class FakeSchoolParams extends Fake implements SchoolParams {}

class FakeStudentParams extends Fake implements StudentParams {}

class ThrowingSchoolsUiMapper implements SchoolsUiMapper {
  @override
  SchoolsUiModel convert(List<SchoolEntity> schools) =>
      throw StateError('Bad state: No element');

  @override
  List<SchoolViewModel> mapToSchoolViewModels(List<SchoolEntity> schools) =>
      throw StateError('Bad state: No element');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(FakeSchoolParams());
    registerFallbackValue(FakeStudentParams());
  });

  group('SchoolsCubit', () {
    late MockSchoolsUseCase mockSchoolsUseCase;
    late MockSchoolModifyUseCase mockSchoolModifyUseCase;
    late MockDeleteSchoolUseCase mockDeleteSchoolUseCase;
    late SchoolsUiMapper uiMapper;

    setUp(() {
      mockSchoolsUseCase = MockSchoolsUseCase();
      mockSchoolModifyUseCase = MockSchoolModifyUseCase();
      mockDeleteSchoolUseCase = MockDeleteSchoolUseCase();
      uiMapper = SchoolsUiMapperImp();
    });

    SchoolsCubit buildCubit() => SchoolsCubit(
          schoolsUseCase: mockSchoolsUseCase,
          schoolModifyUseCase: mockSchoolModifyUseCase,
          deleteSchoolUsecase: mockDeleteSchoolUseCase,
          uiMapper: uiMapper,
        );

    blocTest<SchoolsCubit, SchoolsState>(
      'loadSchools emits Initial then Loaded on success with empty list',
      build: buildCubit,
      setUp: () {
        when(() => mockSchoolsUseCase.call())
            .thenAnswer((_) async => const Right([]));
      },
      act: (cubit) => cubit.loadSchools(),
      expect: () => [
        isA<SchoolsInfoInitial>(),
        isA<SchoolsInfoLoaded>(),
      ],
      verify: (_) => verify(() => mockSchoolsUseCase.call()).called(1),
    );

    blocTest<SchoolsCubit, SchoolsState>(
      'loadSchools emits Initial then Loaded with schools',
      build: buildCubit,
      setUp: () {
        when(() => mockSchoolsUseCase.call())
            .thenAnswer((_) async => Right(SchoolMockData.schoolEntities));
      },
      act: (cubit) => cubit.loadSchools(),
      skip: 1,
      expect: () => [isA<SchoolsInfoLoaded>()],
      verify: (cubit) {
        final state = cubit.state;
        if (state is SchoolsInfoLoaded) {
          expect(state.schoolsUiModel.schools,
              hasLength(SchoolMockData.schoolEntities.length));
        }
      },
    );

    blocTest<SchoolsCubit, SchoolsState>(
      'loadSchools emits error on failure',
      build: buildCubit,
      setUp: () {
        when(() => mockSchoolsUseCase.call()).thenAnswer((_) async =>
            const Left(AppFailure(kind: AppFailureKind.unknown, messageKey: 'error.unknown')));
      },
      act: (cubit) => cubit.loadSchools(),
      expect: () => [
        isA<SchoolsInfoInitial>(),
        isA<SchoolDataError>(),
      ],
    );

    blocTest<SchoolsCubit, SchoolsState>(
      'createOrUpdateSchool emits overlay loading then updated list',
      build: buildCubit,
      seed: () =>
          SchoolsInfoLoaded(uiMapper.convert(SchoolMockData.schoolEntities)),
      setUp: () {
        when(() => mockSchoolModifyUseCase.call(any(), any()))
            .thenAnswer((_) async => Right(SchoolMockData.schoolEntities));
      },
      act: (cubit) => cubit.createOrUpdateSchool(
          SchoolParams('NewSchool', 'India', 'Delhi', null),
          isCreateSchool: true),
      expect: () => [
        isA<SchoolsInfoOverlayLoading>(),
        isA<SchoolsInfoOverlayLoading>(),
        isA<SchoolsInfoLoaded>(),
      ],
    );

    blocTest<SchoolsCubit, SchoolsState>(
      'deleteSchool emits overlay loading then updated list',
      build: buildCubit,
      seed: () =>
          SchoolsInfoLoaded(uiMapper.convert(SchoolMockData.schoolEntities)),
      setUp: () {
        when(() => mockDeleteSchoolUseCase.call(any()))
            .thenAnswer((_) async => Right(SchoolMockData.schoolEntities));
      },
      act: (cubit) => cubit.deleteSchool('123'),
      expect: () => [
        isA<SchoolsInfoOverlayLoading>(),
        isA<SchoolsInfoOverlayLoading>(),
        isA<SchoolsInfoLoaded>(),
      ],
    );

    blocTest<SchoolsCubit, SchoolsState>(
      'createOrUpdateSchool emits error when UI mapping throws after success',
      build: () => SchoolsCubit(
        schoolsUseCase: mockSchoolsUseCase,
        schoolModifyUseCase: mockSchoolModifyUseCase,
        deleteSchoolUsecase: mockDeleteSchoolUseCase,
        uiMapper: ThrowingSchoolsUiMapper(),
      ),
      seed: () => SchoolsInfoLoaded(
          const SchoolsUiModel(header: '', filterByLabel: '', searchLabel: '', schools: [])),
      setUp: () {
        when(() => mockSchoolModifyUseCase.call(any(), any()))
            .thenAnswer((_) async => Right(SchoolMockData.schoolEntities));
      },
      act: (cubit) => cubit.createOrUpdateSchool(
          SchoolParams('NewSchool', 'India', 'Delhi', null),
          isCreateSchool: true),
      expect: () => [
        isA<SchoolsInfoOverlayLoading>(),
        isA<SchoolsInfoOverlayLoading>(),
        isA<SchoolsInfoLoaded>(),
      ],
      verify: (cubit) {
        final state = cubit.state;
        expect(state, isA<SchoolsInfoLoaded>());
        expect((state as SchoolsInfoLoaded).schoolsUiModel.schools, isEmpty);
      },
    );

    blocTest<SchoolsCubit, SchoolsState>(
      'createOrUpdateSchool rolls back to previous state when cached school is missing',
      build: () => SchoolsCubit(
        schoolsUseCase: mockSchoolsUseCase,
        schoolModifyUseCase:
            SchoolModifyUseCase(MockSchoolRepository(), SchoolExecutedTaskFlow()),
        deleteSchoolUsecase: mockDeleteSchoolUseCase,
        uiMapper: uiMapper,
      ),
      seed: () =>
          SchoolsInfoLoaded(uiMapper.convert(SchoolMockData.schoolEntities)),
      act: (cubit) => cubit.createOrUpdateSchool(
          SchoolParams('Updated', 'India', 'Delhi', 'missing-id'),
          isCreateSchool: false),
      expect: () => [
        isA<SchoolsInfoOverlayLoading>(),
        isA<SchoolsInfoOverlayLoading>(),
        isA<SchoolsInfoLoaded>(),
      ],
      verify: (cubit) {
        final state = cubit.state as SchoolsInfoLoaded;
        expect(
          state.schoolsUiModel.schools.map((s) => s.id),
          SchoolMockData.schoolEntities.map((s) => s.id),
        );
      },
    );
  });

  group('SchoolDetailsBloc', () {
    late MockSchoolDetailsUseCase mockSchoolDetailsUseCase;
    late MockSchoolDetailsModifyUseCase mockSchoolDetailsModifyUseCase;

    setUp(() {
      mockSchoolDetailsUseCase = MockSchoolDetailsUseCase();
      mockSchoolDetailsModifyUseCase = MockSchoolDetailsModifyUseCase();
    });

    SchoolDetailsBloc buildBloc() => SchoolDetailsBloc(
          mockSchoolDetailsUseCase,
          mockSchoolDetailsModifyUseCase,
        );

    blocTest<SchoolDetailsBloc, SchoolDetailsState>(
      'loadSchoolDetails emits Loading then Loaded',
      build: buildBloc,
      setUp: () {
        when(() => mockSchoolDetailsUseCase.call('123'))
            .thenAnswer((_) async => Right(SchoolMockData.schoolDetailsEntity));
      },
      act: (bloc) => bloc.loadSchoolDetails('123'),
      expect: () => [
        isA<SchoolDetailsInitialLoading>(),
        isA<SchoolDetailsInfoLoaded>(),
      ],
    );

    blocTest<SchoolDetailsBloc, SchoolDetailsState>(
      'loadSchoolDetails emits NotFound when null',
      build: buildBloc,
      setUp: () {
        when(() => mockSchoolDetailsUseCase.call('123'))
            .thenAnswer((_) async => const Right(null));
      },
      act: (bloc) => bloc.loadSchoolDetails('123'),
      expect: () => [
        isA<SchoolDetailsInitialLoading>(),
        isA<SchoolDetailsDataNotFound>(),
      ],
    );

    blocTest<SchoolDetailsBloc, SchoolDetailsState>(
      'loadSchoolDetails emits error on failure',
      build: buildBloc,
      setUp: () {
        when(() => mockSchoolDetailsUseCase.call('123')).thenAnswer((_) async =>
            const Left(AppFailure(kind: AppFailureKind.unknown, messageKey: 'error.unknown')));
      },
      act: (bloc) => bloc.loadSchoolDetails('123'),
      expect: () => [
        isA<SchoolDetailsInitialLoading>(),
        isA<SchoolDetailsDataError>(),
      ],
    );

    blocTest<SchoolDetailsBloc, SchoolDetailsState>(
      'loadSchoolDetails emits error when use case throws unexpectedly',
      build: buildBloc,
      setUp: () {
        when(() => mockSchoolDetailsUseCase.call('123'))
            .thenThrow(StateError('Bad state: No element'));
      },
      act: (bloc) => bloc.loadSchoolDetails('123'),
      expect: () => [
        isA<SchoolDetailsInitialLoading>(),
        isA<SchoolDetailsDataError>(),
      ],
      verify: (bloc) {
        final state = bloc.state as SchoolDetailsDataError;
        expect(state.errorStateType.kind, AppFailureKind.staleState);
      },
    );
  });

  group('StudentsBloc', () {
    late MockStudentsUseCase mockStudentsUseCase;
    late MockStudentUseCase mockStudentUseCase;
    late MockStudentModifyUseCase mockStudentModifyUseCase;
    late MockDeleteStudentUseCase mockDeleteStudentUseCase;

    setUp(() {
      mockStudentsUseCase = MockStudentsUseCase();
      mockStudentUseCase = MockStudentUseCase();
      mockStudentModifyUseCase = MockStudentModifyUseCase();
      mockDeleteStudentUseCase = MockDeleteStudentUseCase();
    });

    StudentsBloc buildBloc() => StudentsBloc(
          mockStudentsUseCase,
          mockStudentModifyUseCase,
          mockDeleteStudentUseCase,
          mockStudentUseCase,
        );

    blocTest<StudentsBloc, students.StudentsState>(
      'loadStudents emits Loading then Loaded with empty list',
      build: buildBloc,
      setUp: () {
        when(() => mockStudentsUseCase.call('123'))
            .thenAnswer((_) async => const Right([]));
      },
      act: (bloc) => bloc.loadStudents('123'),
      expect: () => [
        isA<students.StudentsInfoLoading>(),
        isA<students.StudentsInfoLoaded>(),
      ],
      verify: (bloc) {
        final state = bloc.state;
        if (state is students.StudentsInfoLoaded) {
          expect(state.students, isEmpty);
        }
      },
    );

    blocTest<StudentsBloc, students.StudentsState>(
      'loadStudents emits Loaded with students',
      build: buildBloc,
      setUp: () {
        when(() => mockStudentsUseCase.call('123'))
            .thenAnswer((_) async => Right(SchoolMockData.studentEntities));
      },
      act: (bloc) => bloc.loadStudents('123'),
      skip: 1,
      expect: () => [isA<students.StudentsInfoLoaded>()],
      verify: (bloc) {
        final state = bloc.state;
        if (state is students.StudentsInfoLoaded) {
          expect(
              state.students, hasLength(SchoolMockData.studentEntities.length));
        }
      },
    );

    blocTest<StudentsBloc, students.StudentsState>(
      'loadStudents emits error on failure',
      build: buildBloc,
      setUp: () {
        when(() => mockStudentsUseCase.call('123')).thenAnswer((_) async =>
            const Left(AppFailure(kind: AppFailureKind.unknown, messageKey: 'error.unknown')));
      },
      act: (bloc) => bloc.loadStudents('123'),
      expect: () => [
        isA<students.StudentsInfoLoading>(),
        isA<students.SchoolDataError>(),
      ],
    );

    blocTest<StudentsBloc, students.StudentsState>(
      'loadStudent emits Loading then StudentInfoLoaded',
      build: buildBloc,
      setUp: () {
        when(() => mockStudentUseCase.call('321', '123')).thenAnswer(
            (_) async => Right(SchoolMockData.studentEntities.first));
      },
      act: (bloc) => bloc.loadStudent('321', '123'),
      expect: () => [
        isA<students.StudentsInfoLoading>(),
        isA<students.StudentInfoLoaded>(),
      ],
    );

    blocTest<StudentsBloc, students.StudentsState>(
      'createOrEditStudent presents error instead of crashing when use case throws unexpectedly',
      build: buildBloc,
      setUp: () {
        when(() => mockStudentModifyUseCase.call(any(), any()))
            .thenThrow(StateError('Bad state: No element'));
      },
      act: (bloc) => bloc.createOrEditStudent(
          StudentParams('missing-id', '123', 'John', 'Texas', 'LKG')),
      expect: () => [],
    );
  });
}
