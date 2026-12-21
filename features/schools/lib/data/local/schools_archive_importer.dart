import 'package:app_offline/app_offline.dart';
import 'package:flutter/services.dart';

class SchoolsArchiveImporter {
  SchoolsArchiveImporter(this.database);
  final LazyAppDatabase database;

  Future<void> importData(SeedProgress onProgress) async {
    const schoolsFile = 'school_data/schools.json';
    const studentsFile = 'school_data/students.json';
    onProgress('Loading Schools archive', 10);
    final asset = await rootBundle.load('asset/school_data.zip');
    onProgress('Reading Schools archive', 40);
    final entries = await decodeArchiveJson(
      asset.buffer.asUint8List(asset.offsetInBytes, asset.lengthInBytes),
      {schoolsFile, studentsFile},
    );
    await (await database.database).transaction((session) async {
      onProgress('Importing schools', 70);
      await session.deleteTableData('schools');
      final schools = entries[schoolsFile] as Map<String, dynamic>;
      for (final school in schools.values) {
        await session.insertData(
            'schools', Map<String, Object?>.from(school as Map));
      }
      onProgress('Importing students', 80);
      await session.deleteTableData('students');
      final groups = entries[studentsFile] as Map<String, dynamic>;
      for (final group in groups.values) {
        for (final student in (group as Map).values) {
          await session.insertData(
              'students', Map<String, Object?>.from(student as Map));
        }
      }
    });
    onProgress('Complete', 100);
  }
}
