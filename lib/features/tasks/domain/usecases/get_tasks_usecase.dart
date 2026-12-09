import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';
import 'package:getlead_hq/features/tasks/domain/repositories/tasks_repository.dart';

/// Loads ALL my tasks, page by page.
///
/// The summary cards (Due today, In progress) are counted from this list,
/// because the backend will not add those counts to `/dashboard/my`
/// (agreed with the backend developer). So every page must be loaded,
/// not only the first 20 tasks.
class GetTasksUsecase {
  final TasksRepository repository;

  const GetTasksUsecase(this.repository);

  static const int pageSize = 20;

  /// Safety limit: 50 pages × 20 = 1000 tasks.
  static const int maxPages = 50;

  Future<List<TaskEntity>> call({String? status}) async {
    final tasks = <TaskEntity>[];
    final seenIds = <int>{};

    for (var page = 1; page <= maxPages; page++) {
      final batch = await repository.getTasks(page: page, limit: pageSize, status: status);

      final newTasks = batch.where((t) => seenIds.add(t.id)).toList();
      tasks.addAll(newTasks);

      // Last page: fewer than a full page. Also stop if the server
      // ignored `page` and sent the same tasks again.
      if (batch.length < pageSize || newTasks.isEmpty) break;
    }
    return tasks;
  }
}
