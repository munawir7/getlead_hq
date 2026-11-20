import '../entities/task_entity.dart';
import '../repositories/tasks_repository.dart';

class GetTasksUsecase {
  final TasksRepository repository;
  
  GetTasksUsecase(this.repository);

  Future<List<TaskEntity>> call({
    int page = 1,
    int limit = 20,
    String? status,
  }) {
    return repository.getTasks(
      page: page,
      limit: limit,
      status: status,
    );
  }
}