import 'package:getlead_hq/features/tasks/domain/entities/task_detail_entity.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';

/// What the app needs for tasks. The data layer implements it.
abstract class TasksRepository {
  /// One page of my tasks, optionally only one [status].
  Future<List<TaskEntity>> getTasks({int page = 1, int limit = 20, String? status});

  /// A task with its comments and history.
  Future<TaskDetailEntity> getTaskDetail(int id);

  /// Changes fields of a task, e.g. `{'status': 'done'}`.
  Future<void> updateTask(int id, Map<String, dynamic> data);

  Future<void> addComment(int id, String comment);

  Future<void> createTask(Map<String, dynamic> data);
}
