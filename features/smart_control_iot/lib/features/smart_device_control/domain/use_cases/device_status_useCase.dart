import 'package:app_core/core/data/network/app_failure.dart';
import 'package:fpdart/fpdart.dart';

import '../repository/smart_device_control_repo.dart';

class SmartDeviceStatusUseCase {
  final SmartDeviceControlRepository _repository;

  SmartDeviceStatusUseCase(this._repository);

  Future<Either<AppFailure, bool>> call(String ip) => _repository.getStatus(ip);

}
