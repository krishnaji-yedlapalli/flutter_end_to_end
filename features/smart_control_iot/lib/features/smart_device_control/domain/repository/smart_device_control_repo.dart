import 'package:app_core/core/data/network/app_failure.dart';
import 'package:fpdart/fpdart.dart';
abstract class SmartDeviceControlRepository {
  Future<Either<AppFailure, bool>> getStatus(String ip);
  Future<Either<AppFailure, bool>> on(String ip);
  Future<Either<AppFailure, bool>> off(String ip);
}
