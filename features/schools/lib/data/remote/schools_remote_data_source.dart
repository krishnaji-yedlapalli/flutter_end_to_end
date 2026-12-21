import 'package:app_core/core/data/network/network_client.dart';
import 'package:app_core/core/data/urls.dart';
import 'package:app_core/core/data/utils/service_enums_typedef.dart';

import '../model/school_model.dart';
import 'schools_remote_request.dart';

class SchoolsRemoteDataSource {
  SchoolsRemoteDataSource(this.client);
  final NetworkClient client;

  Future<List<SchoolModel>> fetchSchools() async {
    final data = await schoolsRemoteRequest(client, Urls.schools);
    final values = data is Map
        ? data.values
        : data is List
            ? data
            : const [];
    return values
        .map((value) =>
            SchoolModel.fromJson(Map<String, dynamic>.from(value as Map)))
        .toList();
  }

  Future<SchoolModel> upsertSchool(SchoolModel school) async {
    final data = await schoolsRemoteRequest(client, Urls.schools,
        method: RequestType.patch, body: {school.id: school.toJson()});
    if (data is! Map || data.isEmpty) throw StateError('Empty school response');
    return SchoolModel.fromJson(
        Map<String, dynamic>.from(data.values.first as Map));
  }

  Future<void> deleteSchool(String id) async {
    await schoolsRemoteRequest(client, '${Urls.schools}/$id',
        method: RequestType.delete);
  }
}
