import 'package:app_core/analytics_exception_handler/error_presenter.dart';
import 'package:app_core/core/data/network/app_failure_mapper.dart';
import 'package:app_core/core/routing/routing_exports.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:schools/presentation/cubit/school_details_bloc/schools_details_state.dart';

import '../../../domain/use_cases/use_cases.dart';
import '../../../shared/models/school_details_view_model.dart';
import '../../../shared/params/school_details_param.dart';

class SchoolDetailsBloc extends Cubit<SchoolDetailsState> {
  SchoolDetailsBloc(
      this._schoolDetailsUseCase, this._schoolDetailsModifyUseCase)
      : super(const SchoolDetailsInitial());

  final SchoolDetailsUseCase _schoolDetailsUseCase;
  final SchoolDetailsModifyUseCase _schoolDetailsModifyUseCase;

  Future<void> loadSchoolDetails(String schoolId) async {
    emit(const SchoolDetailsInitialLoading());

    try {
      var result = await _schoolDetailsUseCase.call(schoolId);

      switch (result) {
        case Right(value: final schoolDetails):
          if (schoolDetails != null) {
            emit(SchoolDetailsInfoLoaded(
                SchoolDetailsViewModel.fromEntity(schoolDetails)));
          } else {
            emit(const SchoolDetailsDataNotFound());
          }
        case Left(value: final errorDetails):
          emit(SchoolDetailsDataError(errorDetails));
      }
    } catch (e, st) {
      emit(SchoolDetailsDataError(appFailureFrom(e, st)));
    }
  }

  Future<void> createOrEditSchoolDetails(
      SchoolDetailsParams schoolDetails) async {
    NavigationKeys.navigatorKey.currentContext?.loaderOverlay.show();

    try {
      var result = await _schoolDetailsModifyUseCase.call(schoolDetails);

      NavigationKeys.navigatorKey.currentContext?.loaderOverlay.hide();

      switch (result) {
        case Right(value: final entity):
          emit(SchoolDetailsInfoLoaded(
              SchoolDetailsViewModel.fromEntity(entity)));
        case Left(value: final failure):
          final context = NavigationKeys.navigatorKey.currentContext;
          if (context != null) ErrorPresenter.presentToast(failure, context);
      }
    } catch (e, st) {
      NavigationKeys.navigatorKey.currentContext?.loaderOverlay.hide();
      final context = NavigationKeys.navigatorKey.currentContext;
      if (context != null) {
        ErrorPresenter.presentToast(appFailureFrom(e, st), context);
      }
    }
  }
}
