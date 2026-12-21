import 'package:app_core/core/data/utils/service_enums_typedef.dart';

abstract interface class TypedError {
  DataErrorStateType get errorType;
  String? get errorMessage;
}
