import 'package:app_core/core/data/network/network_client.dart';
import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/data/network/app_failure_mapper.dart';
import 'package:fpdart/fpdart.dart';
import 'package:smart_control_iot/features/smart_device_control/domain/repository/smart_device_control_repo.dart';

class SmartDeviceControlRepositoryImpl implements SmartDeviceControlRepository {
  final NetworkClient _client;

  final String baseUrl = 'http://192.168.1.37/';

  SmartDeviceControlRepositoryImpl(this._client);

  @override
  Future<Either<AppFailure, bool>> getStatus(String ip) async {
    var response = await _client.makeRequest<dynamic>(baseUrl: ip, url: 'status');
    return response.match(Left.new, (value) {
      try {
        return Right(int.parse(value.data.toString()) == 1);
      } catch (error) {
        return Left(appFailureFrom(error));
      }
    });
  }

  @override
  Future<Either<AppFailure, bool>> on(String ip) async {
    var response = await _client.makeRequest<dynamic>(baseUrl: ip, url: 'turnOn');
    return response.match(Left.new, (value) {
      try {
        return Right(int.parse(value.data.toString()) == 1);
      } catch (error) {
        return Left(appFailureFrom(error));
      }
    });
  }

  @override
  Future<Either<AppFailure, bool>> off(String ip) async {
    var response = await _client.makeRequest<dynamic>(baseUrl: ip, url: 'turnOff');
    return response.match(Left.new, (value) {
      try {
        return Right(int.parse(value.data.toString()) == 1);
      } catch (error) {
        return Left(appFailureFrom(error));
      }
    });
  }
}
