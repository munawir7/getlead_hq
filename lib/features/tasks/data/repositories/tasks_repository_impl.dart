import 'package:getlead_hq/features/tasks/domain/entities/task_detail_entity.dart';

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
  @override
Future<TaskDetailEntity> getTaskDetail(int id) {
  return remoteDatasource.getTaskDetail(id);
}
 
 @override  
 Future<void> updateTask(int id, Map<String, dynamic> data ){
  return remoteDatasource.updateTask(id, data);
 }

 @override  
  Future<void> addComment(int id, String comment){
    return remoteDatasource.addComment(id, comment);
  }

  @override  
   Future<void> createTask(Map<String, dynamic>data){
    return remoteDatasource.createTask(data);
   }
  }