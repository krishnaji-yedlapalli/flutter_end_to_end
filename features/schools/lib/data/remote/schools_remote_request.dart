import 'package:app_core/core/data/network/network_client.dart';
import 'package:app_core/core/data/utils/service_enums_typedef.dart';

Future<dynamic> schoolsRemoteRequest(NetworkClient client, String url,
    {RequestType method = RequestType.get, Object? body}) async {
  final result = await client.makeRequest<dynamic>(url: url, method: method, body: body);
  return result.fold((failure) => throw failure, (response) => response.data);
}
