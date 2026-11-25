import 'package:getlead_hq/features/tasks/domain/repositories/tasks_repository.dart';

class CreateTaskUseCase {
  final TasksRepository repository;

  CreateTaskUseCase(this.repository);

  Future<void> call(Map<String, dynamic>data){
    return repository.createTask(data);
  }
}