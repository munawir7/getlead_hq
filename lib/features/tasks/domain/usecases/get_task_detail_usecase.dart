import 'package:getlead_hq/features/tasks/domain/entities/task_detail_entity.dart';
import 'package:getlead_hq/features/tasks/domain/repositories/tasks_repository.dart';

/// Loads a task with its comments and history.
class GetTaskDetailUsecase {
  final TasksRepository repository;

  const GetTaskDetailUsecase(this.repository);

  Future<TaskDetailEntity> call(int id) => repository.getTaskDetail(id);
}
