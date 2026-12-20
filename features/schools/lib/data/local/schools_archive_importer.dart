import 'package:app_core/core/data/db/dumping_offline_data.dart';
import 'package:app_core/core/data/db/offline_data_importer.dart';
import 'package:app_core/core/data/utils/db_constants.dart';
import 'package:flutter/services.dart';
import 'package:schools/data/local/schools_db_handler.dart';

class SchoolsArchiveImporter {
  final SchoolsDbHandler handler;

  SchoolsArchiveImporter(this.handler);

  Future<void> importData(ImportProgress onProgress) async {
    const schoolsFile = 'school_data/schools.json';
    const studentsFile = 'school_data/students.json';

    onProgress('Loading Schools archive', 10);
    final asset = await rootBundle.load('asset/school_data.zip');
    onProgress('Reading Schools archive', 40);
    final entries = await decodeArchiveJson(
      asset.buffer.asUint8List(asset.offsetInBytes, asset.lengthInBytes),
      {schoolsFile, studentsFile},
    );

    await handler.dbHandler.transaction((database) async {
      onProgress('Importing schools', 70);
      await database.deleteTableData(SchoolDbConstants.schoolsTableName);
      final schools = entries[schoolsFile] as Map<String, dynamic>;
      for (final school in schools.values) {
        await database.insertData(
          SchoolDbConstants.schoolsTableName,
          school as Map<String, dynamic>,
        );
      }

      onProgress('Importing students', 80);
      await database.deleteTableData(SchoolDbConstants.studentsTableName);
      final students = entries[studentsFile] as Map<String, dynamic>;
      for (final group in students.values.cast<Map<String, dynamic>>()) {
        for (final student in group.values) {
          await database.insertData(
            SchoolDbConstants.studentsTableName,
            student as Map<String, dynamic>,
          );
        }
      }
    });
  }
}
