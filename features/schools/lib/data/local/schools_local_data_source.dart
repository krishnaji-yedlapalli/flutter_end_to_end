import 'package:app_offline/app_offline.dart';

import '../model/school_model.dart';

class SchoolsLocalDataSource extends SqliteLocalDataSource<SchoolModel> {
  SchoolsLocalDataSource(super.database) : super(table: 'schools');

  @override
  SchoolModel fromRow(DatabaseRow row) =>
      SchoolModel.fromJson(Map<String, dynamic>.from(row));

  @override
  DatabaseRow toRow(SchoolModel model) => model.toJson();
}
