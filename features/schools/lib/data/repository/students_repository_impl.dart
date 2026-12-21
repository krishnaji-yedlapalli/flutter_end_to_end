import 'package:app_offline/app_offline.dart';
import 'package:schools/domain/entities/entities.dart';
import '../../domain/repository/repository.dart';
import '../local/students_local_data_source.dart';
import '../model/student_model.dart';
import '../remote/students_remote_data_source.dart';

class StudentsRepositoryImpl implements StudentsRepository {
  StudentsRepositoryImpl(this._remote, this._local, this._coordinator);
  final StudentsRemoteDataSource _remote;
  final StudentsLocalDataSource _local;
  final OfflineCoordinator _coordinator;

  @override
  Future<StudentEntity?> fetchStudent(String studentId, String schoolId) async {
    final model = await _coordinator.read<StudentModel?>(
      feature: 'schools',
      remote: () => _remote.fetch(studentId, schoolId),
      local: () => _local.getById(studentId),
    );
    return model?.toEntity();
  }

  @override
  Future<List<StudentEntity>> fetchStudents(String schoolId) async {
    final models = await _coordinator.read<List<StudentModel>>(
      feature: 'schools',
      remote: () => _remote.fetchAll(schoolId),
      local: () => _local.getBySchoolId(schoolId),
    );
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<StudentEntity> createOrEditStudent(StudentEntity student) async {
    final model = StudentModel.fromEntity(student);
    final saved = await _coordinator.write<StudentModel>(
      feature: 'schools',
      entity: 'student',
      entityId: model.id,
      payload: model.toJson(),
      context: {'schoolId': model.schoolId},
      priority: 13,
      remote: () => _remote.upsert(model),
      local: () async {
        await _local.upsert(model);
        return model;
      },
    );
    return saved.toEntity();
  }

  @override
  Future<bool> deleteStudent(String studentId, String schoolId) async {
    await _coordinator.delete(
      feature: 'schools',
      entity: 'student',
      entityId: studentId,
      context: {'schoolId': schoolId},
      priority: 21,
      remote: () => _remote.delete(studentId, schoolId),
      local: () => _local.delete(studentId),
    );
    return true;
  }
}
