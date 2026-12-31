import 'package:app_core/analytics_exception_handler/error_presenter.dart';
import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/data/network/app_failure_mapper.dart';
import 'package:app_core/core/routing/routing_exports.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../domain/entities/entities.dart';
import '../../../domain/use_cases/use_cases.dart';
import '../../../shared/params/school_params.dart';
import '../../ui_mappers/schools_ui_mapper.dart';
import '../../ui_models/schools_ui_model.dart';

part 'schools_state.dart';

class SchoolsCubit extends Cubit<SchoolsState> {
  SchoolsCubit(
      {required SchoolsUseCase schoolsUseCase,
      required SchoolModifyUseCase schoolModifyUseCase,
      required DeleteSchoolUseCase deleteSchoolUsecase,
      required SchoolsUiMapper uiMapper})
      : _schoolUseCase = schoolsUseCase,
        _schoolModifyUseCase = schoolModifyUseCase,
        _deleteSchoolUseCase = deleteSchoolUsecase,
        _uiMapper = uiMapper,
        super(const SchoolsInfoLoading());

  final SchoolsUseCase _schoolUseCase;
  final SchoolModifyUseCase _schoolModifyUseCase;
  final DeleteSchoolUseCase _deleteSchoolUseCase;
  final SchoolsUiMapper _uiMapper;

  Future<void> loadSchools() async {
    /// Loading labels
    final uiModel = _uiMapper.convert([]);
    emit(SchoolsInfoInitial(uiModel));

    try {
      var result = await _schoolUseCase.call();

      switch (result) {
        case Right(value: final schoolEntities):
          emit(SchoolsInfoLoaded(_uiMapper.convert(schoolEntities)));
        case Left(value: final errorDetails):
          emit(SchoolDataError(errorDetails));
      }
    } catch (e, st) {
      emit(SchoolDataError(appFailureFrom(e, st)));
    }
  }

  Future<void> createOrUpdateSchool(SchoolParams params,
      {bool isCreateSchool = false}) async {
    if (state is! SchoolsInfoLoaded) {
      return;
    }
    final previousState = state as SchoolsInfoLoaded;

    emit(const SchoolsInfoOverlayLoading(isLoading: true));

    try {
      var result = await _schoolModifyUseCase.call(params, isCreateSchool);

      emit(const SchoolsInfoOverlayLoading(isLoading: false));

      switch (result) {
        case Right(value: final schoolEntities):
          _updateSchools(
              prevUiModel: previousState.schoolsUiModel,
              schoolEntities: schoolEntities);

        case Left(value: final failure):
          emit(previousState);
          _presentError(failure);
      }
    } catch (e, st) {
      emit(const SchoolsInfoOverlayLoading(isLoading: false));
      emit(previousState);
      _presentError(appFailureFrom(e, st));
    }
  }

  Future<void> deleteSchool(String schoolId) async {
    if (state is! SchoolsInfoLoaded) {
      return;
    }
    final previousState = state as SchoolsInfoLoaded;

    emit(const SchoolsInfoOverlayLoading(isLoading: true));

    try {
      var result = await _deleteSchoolUseCase.call(schoolId);
      emit(const SchoolsInfoOverlayLoading(isLoading: false));

      switch (result) {
        case Right(value: final schoolEntities):
          _updateSchools(
              prevUiModel: previousState.schoolsUiModel,
              schoolEntities: schoolEntities);

        case Left(value: final failure):
          emit(previousState);
          _presentError(failure);
      }
    } catch (e, st) {
      emit(const SchoolsInfoOverlayLoading(isLoading: false));
      emit(previousState);
      _presentError(appFailureFrom(e, st));
    }
  }

  void _presentError(AppFailure failure) {
    final context = NavigationKeys.navigatorKey.currentContext;
    if (context != null) ErrorPresenter.presentToast(failure, context);
  }

  void _updateSchools(
      {required SchoolsUiModel prevUiModel,
      required List<SchoolEntity> schoolEntities}) {
    final updatedUiModel = prevUiModel.copyWith(
        schools: _uiMapper.mapToSchoolViewModels(schoolEntities));

    emit(SchoolsInfoLoaded(updatedUiModel));
  }
}
