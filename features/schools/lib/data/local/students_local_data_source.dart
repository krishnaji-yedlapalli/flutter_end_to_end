import 'package:app_offline/app_offline.dart';

import '../model/student_model.dart';

class StudentsLocalDataSource extends SqliteLocalDataSource<StudentModel> {
  StudentsLocalDataSource(super.database) : super(table: 'students');

  @override
  StudentModel fromRow(DatabaseRow row) =>
      StudentModel.fromJson(Map<String, dynamic>.from(row));

  @override
  DatabaseRow toRow(StudentModel model) => model.toJson();

  Future<List<StudentModel>> getBySchoolId(String schoolId) =>
      getWhere('schoolId', schoolId);

  Future<void> deleteBySchoolId(String schoolId) =>
      deleteWhere('schoolId', schoolId);
}
