import 'package:app_core/core/data/network/network_client.dart';
import 'package:app_core/core/data/urls.dart';
import 'package:app_core/core/data/utils/service_enums_typedef.dart';

import '../model/student_model.dart';
import 'schools_remote_request.dart';

class StudentsRemoteDataSource {
  StudentsRemoteDataSource(this.client);
  final NetworkClient client;

  Future<List<StudentModel>> fetchAll(String schoolId) async {
    final data =
        await schoolsRemoteRequest(client, '${Urls.students}/$schoolId');
    final values = data is Map
        ? data.values
        : data is List
            ? data
            : const [];
    return values
        .map((value) =>
            StudentModel.fromJson(Map<String, dynamic>.from(value as Map)))
        .toList();
  }

  Future<StudentModel?> fetch(String id, String schoolId) async {
    final data =
        await schoolsRemoteRequest(client, '${Urls.students}/$schoolId/$id');
    return data == null
        ? null
        : StudentModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<StudentModel> upsert(StudentModel student) async {
    final data = await schoolsRemoteRequest(
        client, '${Urls.students}/${student.schoolId}',
        method: RequestType.patch, body: {student.id: student.toJson()});
    if (data is! Map || data.isEmpty) {
      throw StateError('Empty student response');
    }
    return StudentModel.fromJson(
        Map<String, dynamic>.from(data.values.first as Map));
  }

  Future<void> delete(String id, String schoolId) async {
    await schoolsRemoteRequest(client, '${Urls.students}/$schoolId/$id',
        method: RequestType.delete);
  }

  Future<void> deleteAll(String schoolId) async {
    await schoolsRemoteRequest(client, '${Urls.students}/$schoolId',
        method: RequestType.delete);
  }
}
