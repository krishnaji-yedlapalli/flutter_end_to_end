import 'package:app_offline/app_offline.dart';

import '../model/school_details_model.dart';

class SchoolDetailsLocalDataSource
    extends SqliteLocalDataSource<SchoolDetailsModel> {
  SchoolDetailsLocalDataSource(super.database) : super(table: 'school_details');

  @override
  SchoolDetailsModel fromRow(DatabaseRow row) {
    final json = Map<String, dynamic>.from(row);
    json['hostelAvailability'] = json['hostelAvailability'] == 1;
    return SchoolDetailsModel.fromJson(json);
  }

  @override
  DatabaseRow toRow(SchoolDetailsModel model) {
    final row = Map<String, Object?>.from(model.toJson());
    row['hostelAvailability'] = model.hostelAvailability ? 1 : 0;
    return row;
  }
}
