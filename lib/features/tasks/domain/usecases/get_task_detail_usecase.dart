import '../entities/task_detail_entity.dart';
import '../repositories/tasks_repository.dart';

class GetTaskDetailUsecase {
  final TasksRepository repository;

  GetTaskDetailUsecase(this.repository);

  Future<TaskDetailEntity> call(int id) {
    return repository.getTaskDetail(id);
  }
}