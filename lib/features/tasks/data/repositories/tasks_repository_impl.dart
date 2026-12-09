import 'package:getlead_hq/features/tasks/data/datasources/tasks_remote_datasource.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_detail_entity.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';
import 'package:getlead_hq/features/tasks/domain/repositories/tasks_repository.dart';

/// Tasks from the API (`/tasks`).
class TasksRepositoryImpl implements TasksRepository {
  final TasksRemoteDatasource remoteDatasource;

  TasksRepositoryImpl(this.remoteDatasource);

  @override
  Future<List<TaskEntity>> getTasks({int page = 1, int limit = 20, String? status}) {
    return remoteDatasource.getTasks(page: page, limit: limit, status: status);
  }

  @override
  Future<TaskDetailEntity> getTaskDetail(int id) => remoteDatasource.getTaskDetail(id);

  @override
  Future<void> updateTask(int id, Map<String, dynamic> data) =>
      remoteDatasource.updateTask(id, data);

  @override
  Future<void> addComment(int id, String comment) => remoteDatasource.addComment(id, comment);

  @override
  Future<void> createTask(Map<String, dynamic> data) => remoteDatasource.createTask(data);
}
