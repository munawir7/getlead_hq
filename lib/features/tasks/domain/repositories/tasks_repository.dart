import '../entities/task_entity.dart';
import '../entities/task_detail_entity.dart';

abstract class TasksRepository {
  Future<List<TaskEntity>> getTasks({
    int page = 1,
    int limit = 20,
    String? status
  });

  Future<TaskDetailEntity> getTaskDetail(int id);
  Future<void> updateTask(int id, Map<String, dynamic> data);
  Future<void> addComment (int id, String comment);
  Future<void> createTask (Map<String, dynamic> data);
}