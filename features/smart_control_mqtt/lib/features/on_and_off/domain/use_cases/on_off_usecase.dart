import 'package:app_core/core/data/network/app_failure.dart';
import 'package:fpdart/fpdart.dart';
import '../../data/respository/on_off_repository.dart';

class OnOffUsecase {
  final OnOffRepository _repository;

  OnOffUsecase(this._repository);

  Future<Either<AppFailure, bool>> status() async {
    return _repository.getStatus();
  }

  Future<Either<AppFailure, bool>> on() async {
    return _repository.on();
  }

  Future<Either<AppFailure, bool>> off() async {
    return _repository.off();
  }
}
