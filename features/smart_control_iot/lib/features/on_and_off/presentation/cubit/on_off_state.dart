import 'package:app_core/core/data/network/app_failure.dart';
import 'package:equatable/equatable.dart';

abstract class OnOffState extends Equatable {
  const OnOffState();
}

class OnOffStateLoading extends OnOffState {
  @override
  // TODO: implement props
  List<Object?> get props => [];
}

class CurrentOnOffState extends OnOffState {
  final bool status;

  const CurrentOnOffState(this.status);

  @override
  // TODO: implement props
  List<Object?> get props => [];
}

class OnOffLoadFailed extends OnOffState {
  final AppFailure failure;
  const OnOffLoadFailed(this.failure);
  @override
  List<Object?> get props => [failure];
}
