import 'package:app_core/core/data/network/network_client.dart';
import 'package:app_core/core/data/network/network_failure.dart';
import 'package:app_core/core/data/utils/service_enums_typedef.dart';
import 'package:app_offline/app_offline.dart';

Future<dynamic> schoolsRemoteRequest(NetworkClient client, String url,
    {RequestType method = RequestType.get, Object? body}) async {
  final result =
      await client.makeRequest<dynamic>(url: url, method: method, body: body);
  return result.fold((failure) => throw schoolsRemoteFailure(failure),
      (response) => response.data);
}

Object schoolsRemoteFailure(NetworkFailure failure) => switch (failure.type) {
      DataErrorStateType.noInternet => RemoteUnavailable(
          UnavailableReason.noConnection,
          message: failure.message,
          cause: failure),
      DataErrorStateType.timeoutException => RemoteUnavailable(
          UnavailableReason.timeout,
          message: failure.message,
          cause: failure),
      DataErrorStateType.serverNotFound => RemoteUnavailable(
          UnavailableReason.serverError,
          message: failure.message,
          cause: failure),
      _ => Exception(failure.message ?? failure.type.name),
    };
