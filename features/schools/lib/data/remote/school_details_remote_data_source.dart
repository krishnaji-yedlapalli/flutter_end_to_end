import 'package:app_core/core/data/network/network_client.dart';
import 'package:app_core/core/data/urls.dart';
import 'package:app_core/core/data/utils/service_enums_typedef.dart';

import '../model/school_details_model.dart';
import 'schools_remote_request.dart';

class SchoolDetailsRemoteDataSource {
  SchoolDetailsRemoteDataSource(this.client);
  final NetworkClient client;

  Future<SchoolDetailsModel?> fetch(String id) async {
    final data =
        await schoolsRemoteRequest(client, '${Urls.schoolDetails}/$id');
    return data == null
        ? null
        : SchoolDetailsModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<SchoolDetailsModel> upsert(SchoolDetailsModel details) async {
    final data = await schoolsRemoteRequest(client, Urls.schoolDetails,
        method: RequestType.patch, body: {details.id: details.toJson()});
    if (data is! Map || data.isEmpty) {
      throw StateError('Empty details response');
    }
    return SchoolDetailsModel.fromJson(
        Map<String, dynamic>.from(data.values.first as Map));
  }

  Future<void> delete(String id) async {
    await schoolsRemoteRequest(client, '${Urls.schoolDetails}/$id',
        method: RequestType.delete);
  }
}
