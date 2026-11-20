import '../entities/task_entity.dart';

abstract class TasksRepository {
  Future<List<TaskEntity>> getTasks({
    int page = 1,
    int limit = 20,
    String? status
  });
}