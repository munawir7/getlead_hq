import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/tasks_repository.dart';
import '../datasources/tasks_remote_datasource.dart';

class TasksRepositoryImpl implements TasksRepository{
  final TasksRemoteDatasource remoteDatasource;

  TasksRepositoryImpl(this.remoteDatasource);

  @override  
  Future<List<TaskEntity>> getTasks({
    int page = 1,
    int limit = 20,
    String? status,
  }) async {
    return remoteDatasource.getTasks(
      page: page,
      limit: limit,
      status: status
    );
  }
  }