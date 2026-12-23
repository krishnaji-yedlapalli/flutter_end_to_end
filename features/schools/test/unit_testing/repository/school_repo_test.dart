import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/data/network/network_client.dart';
import 'package:app_core/core/data/network/network_response.dart';
import 'package:app_core/core/data/urls.dart';
import 'package:app_core/core/data/utils/service_enums_typedef.dart';
import 'package:app_offline/app_offline.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:schools/data/local/school_details_local_data_source.dart';
import 'package:schools/data/local/schools_local_data_source.dart';
import 'package:schools/data/local/students_local_data_source.dart';
import 'package:schools/data/model/school_model.dart';
import 'package:schools/data/remote/school_details_remote_data_source.dart';
import 'package:schools/data/remote/schools_remote_data_source.dart';
import 'package:schools/data/remote/students_remote_data_source.dart';
import 'package:schools/data/repository/school_details_repository_impl.dart';
import 'package:schools/data/repository/schools_repository_impl.dart';
import 'package:schools/data/repository/students_repository_impl.dart';
import 'package:schools/domain/entities/entities.dart';

import '../../mock_data/school/school_mock_data.dart';

class MockNetworkClient extends Mock implements NetworkClient {}

class MockSchoolsLocal extends Mock implements SchoolsLocalDataSource {}

class MockDetailsLocal extends Mock implements SchoolDetailsLocalDataSource {}

class MockStudentsLocal extends Mock implements StudentsLocalDataSource {}

class MockMonitor extends Mock implements ConnectivityMonitor {}

class MockPlatform extends Mock implements OfflinePlatformSupport {}

class MockLogger extends Mock implements OfflineLogger {}

class MockStore extends Mock implements PendingOperationStore {}

void main() {
  late MockNetworkClient mockNetworkClient;
  late OfflineCoordinator coordinator;

  setUp(() {
    mockNetworkClient = MockNetworkClient();
    final monitor = MockMonitor();
    final platform = MockPlatform();
    when(() => monitor.isConnected).thenReturn(true);
    when(() => platform.isSupported).thenReturn(true);
    coordinator = DefaultOfflineCoordinator(
      connectivity: monitor,
      platform: platform,
      settings: OfflineSettings(),
      store: MockStore(),
      logger: MockLogger(),
      emit: (_) {},
      queueChanged: () async {},
    );
  });

  group('SchoolsRepositoryImpl', () {
    late SchoolsRepositoryImpl repo;

    setUp(() {
      repo = SchoolsRepositoryImpl(
          SchoolsRemoteDataSource(mockNetworkClient),
          MockSchoolsLocal(),
          SchoolDetailsRemoteDataSource(mockNetworkClient),
          MockDetailsLocal(),
          StudentsRemoteDataSource(mockNetworkClient),
          MockStudentsLocal(),
          coordinator);
    });

    test('fetchSchools returns empty list when response data is null',
        () async {
      when(() => mockNetworkClient.makeRequest(
            url: Urls.schools,
          )).thenAnswer((_) async => const Right(NetworkResponse(
            data: null,
            statusCode: 200,
            headers: {},
          )));

      final schools = (await repo.fetchSchools()).fold(
        (failure) => throw StateError(failure.toString()), (value) => value);

      expect(schools, isA<List<SchoolEntity>>());
      expect(schools, isEmpty);
    });

    test('fetchSchools returns schools from map response', () async {
      when(() => mockNetworkClient.makeRequest(
            url: Urls.schools,
          )).thenAnswer((_) async => Right(NetworkResponse(
            data: SchoolMockData.schoolsJson,
            statusCode: 200,
            headers: {},
          )));

      final schools = (await repo.fetchSchools()).fold(
        (failure) => throw StateError(failure.toString()), (value) => value);

      expect(schools.length, 2);
      expect(schools.first.schoolName, 'Kennedy');
    });

    test('createOrEditSchool returns updated entity', () async {
      final school = SchoolMockData.schoolEntities.first;
      final schoolModel = SchoolModel.fromEntity(school);

      when(() => mockNetworkClient.makeRequest(
            url: Urls.schools,
            body: any(named: 'body'),
            method: RequestType.patch,
          )).thenAnswer((_) async => Right(NetworkResponse(
            data: {school.id: schoolModel.toJson()},
            statusCode: 200,
            headers: {},
          )));

      final result = (await repo.createOrEditSchool(school)).fold(
        (failure) => throw StateError(failure.toString()), (value) => value);

      expect(result.schoolName, school.schoolName);
      expect(result.id, school.id);
    });

    test('deleteSchool returns true', () async {
      const schoolId = '123';
      when(() => mockNetworkClient.makeRequest(
            url: '${Urls.schools}/$schoolId',
            method: RequestType.delete,
          )).thenAnswer((_) async => const Right(NetworkResponse(
            data: null,
            statusCode: 200,
            headers: {},
          )));
      when(() => mockNetworkClient.makeRequest(
            url: '${Urls.schoolDetails}/$schoolId',
            method: RequestType.delete,
          )).thenAnswer((_) async => const Right(NetworkResponse(
            data: null,
            statusCode: 200,
            headers: {},
          )));
      when(() => mockNetworkClient.makeRequest(
            url: '${Urls.students}/$schoolId',
            method: RequestType.delete,
          )).thenAnswer((_) async => const Right(NetworkResponse(
            data: null,
            statusCode: 200,
            headers: {},
          )));

      final result = (await repo.deleteSchool(schoolId)).fold(
        (failure) => throw StateError(failure.toString()), (value) => value);

      expect(result, true);
    });
  });

  group('SchoolsDetailsRepositoryImpl', () {
    late SchoolsDetailsRepositoryImpl repo;

    setUp(() {
      repo = SchoolsDetailsRepositoryImpl(
          SchoolDetailsRemoteDataSource(mockNetworkClient),
          MockDetailsLocal(),
          coordinator);
    });

    test('fetchSchoolDetails propagates failure when offline mode is off',
        () async {
      when(() => mockNetworkClient.makeRequest(
            url: '${Urls.schoolDetails}/123',
          )).thenAnswer((_) async => const Left(AppFailure(
            kind: AppFailureKind.noInternet,
            messageKey: 'error.noInternet',
          )));

      final result = await repo.fetchSchoolDetails('123');
      expect(result.isLeft(), isTrue);
    });

    test('fetchSchoolDetails returns entity when data exists', () async {
      when(() => mockNetworkClient.makeRequest(
            url: '${Urls.schoolDetails}/123',
          )).thenAnswer((_) async => Right(NetworkResponse(
            data: SchoolMockData.schoolDetails.toJson(),
            statusCode: 200,
            headers: {},
          )));

      final result = await repo.fetchSchoolDetails('123');

      expect(result, isNotNull);
      result.match((failure) => fail(failure.toString()),
          (details) => expect(details!.schoolName, 'Oxford'));
    });
  });

  group('StudentsRepositoryImpl', () {
    late StudentsRepositoryImpl repo;

    setUp(() {
      repo = StudentsRepositoryImpl(StudentsRemoteDataSource(mockNetworkClient),
          MockStudentsLocal(), coordinator);
    });

    test('fetchStudents propagates failure when offline mode is off', () async {
      when(() => mockNetworkClient.makeRequest(
            url: '${Urls.students}/123',
          )).thenAnswer((_) async => const Left(AppFailure(
            kind: AppFailureKind.noInternet,
            messageKey: 'error.noInternet',
          )));

      expect((await repo.fetchStudents('123')).isLeft(), isTrue);
    });

    test('fetchStudent propagates failure when offline mode is off', () async {
      when(() => mockNetworkClient.makeRequest(
            url: '${Urls.students}/123/321',
          )).thenAnswer((_) async => const Left(AppFailure(
            kind: AppFailureKind.noInternet,
            messageKey: 'error.noInternet',
          )));

      expect((await repo.fetchStudent('321', '123')).isLeft(), isTrue);
    });

    test('fetchStudent returns entity when data exists', () async {
      when(() => mockNetworkClient.makeRequest(
            url: '${Urls.students}/123/321',
          )).thenAnswer((_) async => Right(NetworkResponse(
            data: SchoolMockData.students.first.toJson(),
            statusCode: 200,
            headers: {},
          )));

      final result = (await repo.fetchStudent('321', '123')).fold(
        (failure) => throw StateError(failure.toString()), (value) => value);

      expect(result, isNotNull);
      expect(result!.studentName, 'john');
    });

    test('deleteStudent returns true', () async {
      when(() => mockNetworkClient.makeRequest(
            url: '${Urls.students}/123/321',
            method: RequestType.delete,
          )).thenAnswer((_) async => const Right(NetworkResponse(
            data: null,
            statusCode: 200,
            headers: {},
          )));

      final result = (await repo.deleteStudent('321', '123')).fold(
        (failure) => throw StateError(failure.toString()), (value) => value);

      expect(result, true);
    });
  });
}
