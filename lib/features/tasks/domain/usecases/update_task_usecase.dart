import '../repositories/tasks_repository.dart';

class UpdateTaskUsecase {
  final TasksRepository repository;

  UpdateTaskUsecase(this.repository);

  Future<void> call(int id, Map<String, dynamic> data) {
    return repository.updateTask(id, data);
  }
}