import 'package:getlead_hq/features/tasks/domain/repositories/tasks_repository.dart';

class AddCommentUseCase {
  final TasksRepository repository;

  AddCommentUseCase(this.repository);

  Future<void> call(int id, String comment){
    return repository.addComment(id, comment);
  }
  
  }