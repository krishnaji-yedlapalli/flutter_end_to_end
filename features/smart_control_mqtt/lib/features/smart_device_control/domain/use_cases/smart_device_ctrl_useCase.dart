import 'package:app_core/core/data/network/app_failure.dart';
import 'package:fpdart/fpdart.dart';

import '../repository/smart_device_control_repo.dart';

class SmartDeviceControlUseCase {
  final SmartDeviceControlRepository _repository;

  SmartDeviceControlUseCase(this._repository);

  Future<Either<AppFailure, bool>> call(String ip, bool isActive) =>
      isActive ? _repository.on(ip) : _repository.off(ip);

}
