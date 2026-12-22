import 'package:app_core/analytics_exception_handler/error_presenter.dart';
import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/routing/routing_exports.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/models/smart_control_model.dart';
import '../../domain/use_cases/device_status_useCase.dart';
import '../../domain/use_cases/smart_device_ctrl_useCase.dart';

part 'smart_device_control_state.dart';

class SmartDeviceControlCubit extends Cubit<SmartDeviceState> {
  final SmartDeviceStatusUseCase _smartDeviceStatusUseCase;
  final SmartDeviceControlUseCase _smartDeviceControlUseCase;
  final SmartControlModel _smartControlModel;

  SmartDeviceControlCubit(this._smartDeviceStatusUseCase,
      this._smartDeviceControlUseCase, this._smartControlModel)
      : super(SmartDeviceLoading());

  Future<void> loadSmartDeviceStatus() async {
    emit(SmartDeviceLoading());
    var status =
        await _smartDeviceStatusUseCase.call(_smartControlModel.ipAddress);
    status.fold((error) {
      emit(SmartDeviceLoadFailed(error));
    }, (status) {
      emit(SmartDeviceLoaded(_smartControlModel));
    });
  }

  Future<void> onSelectionOfSmartTile(SmartControlModel device) async {
    emit(SmartDeviceLoading());
    var res = await _smartDeviceControlUseCase.call(
        device.ipAddress, !device.isActive);
    res.fold((error) {
      final context = NavigationKeys.navigatorKey.currentContext;
      if (context != null) ErrorPresenter.presentToast(error, context);
      emit(SmartDeviceLoaded(_smartControlModel));
    }, (status) {
      _smartControlModel.isActive = status;
      emit(SmartDeviceLoaded(_smartControlModel));
    });
  }

  Future<void> updateDeviceStatus(bool status) async {
    emit(SmartDeviceLoading());
    await Future.delayed(const Duration(seconds: 2));
    _smartControlModel.isActive = status;
    emit(SmartDeviceLoaded(_smartControlModel));
  }
}
