import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';
import 'package:getlead_hq/features/tasks/domain/repositories/tasks_repository.dart';

/// Changes a task's status and / or priority. Only the given fields are
/// sent, the status as its API value ("in_progress"...).
class UpdateTaskUsecase {
  final TasksRepository repository;

  const UpdateTaskUsecase(this.repository);

  Future<void> call(int id, {TaskStatus? status, String? priority}) {
    return repository.updateTask(id, {
      if (status != null) 'status': status.apiValue,
      if (priority != null) 'priority': priority,
    });
  }
}
