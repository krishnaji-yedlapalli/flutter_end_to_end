import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_update_feature/domain/entities/app_update_result.dart';
import 'package:app_update_feature/domain/use_cases/check_app_update_use_case.dart';
import 'package:app_update_feature/presentation/cubit/app_update_cubit.dart';
import 'package:app_update_feature/presentation/cubit/app_update_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCheckAppUpdateUseCase extends Mock implements CheckAppUpdateUseCase {}

void main() {
  late MockCheckAppUpdateUseCase mockUseCase;

  setUp(() {
    mockUseCase = MockCheckAppUpdateUseCase();
  });

  const result = AppUpdateResult(
    status: AppUpdateStatus.upToDate,
    currentOsVersion: '15',
    minSupportedOsVersion: '10',
    currentAppVersion: '1.0.0',
    minSupportedAppVersion: '1.0.0',
    latestAppVersion: '1.0.0',
    updateUrl: 'https://example.com/update',
  );

  group('AppUpdateCubit.checkForUpdate', () {
    blocTest<AppUpdateCubit, AppUpdateState>(
      'emits Loading then Checked on success',
      build: () => AppUpdateCubit(mockUseCase),
      setUp: () {
        when(() => mockUseCase()).thenAnswer((_) async => result);
      },
      act: (cubit) => cubit.checkForUpdate(),
      expect: () => [
        isA<AppUpdateLoading>(),
        isA<AppUpdateChecked>(),
      ],
    );

    blocTest<AppUpdateCubit, AppUpdateState>(
      'emits Loading then a classified AppFailure when the repository throws',
      build: () => AppUpdateCubit(mockUseCase),
      setUp: () {
        when(() => mockUseCase()).thenThrow(StateError('Bad state: No element'));
      },
      act: (cubit) => cubit.checkForUpdate(),
      expect: () => [
        isA<AppUpdateLoading>(),
        isA<AppUpdateError>(),
      ],
      verify: (cubit) {
        final state = cubit.state as AppUpdateError;
        expect(state.failure.kind, AppFailureKind.staleState);
      },
    );
  });

  group('AppUpdateCubit.checkWithSimulatedValues', () {
    blocTest<AppUpdateCubit, AppUpdateState>(
      'emits Loading then Checked on success',
      build: () => AppUpdateCubit(mockUseCase),
      setUp: () {
        when(() => mockUseCase.callWithSimulated(
            osVersion: any(named: 'osVersion'),
            appVersion: any(named: 'appVersion'))).thenAnswer((_) async => result);
      },
      act: (cubit) => cubit.checkWithSimulatedValues(
          osVersion: '15', appVersion: '1.0.0'),
      expect: () => [
        isA<AppUpdateLoading>(),
        isA<AppUpdateChecked>(),
      ],
    );

    blocTest<AppUpdateCubit, AppUpdateState>(
      'emits Loading then a classified AppFailure when the repository throws',
      build: () => AppUpdateCubit(mockUseCase),
      setUp: () {
        when(() => mockUseCase.callWithSimulated(
                osVersion: any(named: 'osVersion'),
                appVersion: any(named: 'appVersion')))
            .thenThrow(Exception('boom'));
      },
      act: (cubit) => cubit.checkWithSimulatedValues(
          osVersion: '15', appVersion: '1.0.0'),
      expect: () => [
        isA<AppUpdateLoading>(),
        isA<AppUpdateError>(),
      ],
      verify: (cubit) {
        final state = cubit.state as AppUpdateError;
        expect(state.failure.kind, AppFailureKind.unknown);
      },
    );
  });
}
