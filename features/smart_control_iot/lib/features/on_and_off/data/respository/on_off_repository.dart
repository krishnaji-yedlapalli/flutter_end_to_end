import 'package:app_core/core/data/network/network_client.dart';
import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/data/network/app_failure_mapper.dart';
import 'package:fpdart/fpdart.dart';

class OnOffRepository {
  final NetworkClient _client;

  final String baseUrl = 'http://192.168.1.9/';

  OnOffRepository(this._client);

  Future<Either<AppFailure, bool>> getStatus() async {
    var response =
        await _client.makeRequest<dynamic>(baseUrl: baseUrl, url: 'status');
    return response.match(Left.new, (value) {
      try {
        return Right(int.parse(value.data.toString()) == 1);
      } catch (error) {
        return Left(appFailureFrom(error));
      }
    });
  }

  Future<Either<AppFailure, bool>> on() async {
    var response =
        await _client.makeRequest<dynamic>(baseUrl: baseUrl, url: 'turnOn');
    return response.match(Left.new, (value) {
      try {
        return Right(int.parse(value.data.toString()) == 1);
      } catch (error) {
        return Left(appFailureFrom(error));
      }
    });
  }

  Future<Either<AppFailure, bool>> off() async {
    var response =
        await _client.makeRequest<dynamic>(baseUrl: baseUrl, url: 'turnOff');
    return response.match(Left.new, (value) {
      try {
        return Right(int.parse(value.data.toString()) == 1);
      } catch (error) {
        return Left(appFailureFrom(error));
      }
    });
  }
}
