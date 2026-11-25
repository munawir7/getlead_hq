import 'package:dio/dio.dart';
import '../models/task_model.dart';
import 'package:getlead_hq/core/constants/api_constants.dart';
import '../models/task_detail_model.dart';

class TasksRemoteDatasource {
  final Dio dio;

  TasksRemoteDatasource(this.dio);

  Future<List<TaskModel>>getTasks({
    int page = 1,
    int limit = 20,
    String? status,
  }) async {
    try {
      final response = await dio.get(
        ApiConstants.tasks,
        queryParameters: {
          'page' : page,
          'limit' : limit,
          if (status != null) 'status': status,
        }
      );

      final List list = response.data['tasks'] as List;
      return list
            .map((e) => TaskModel.fromJson(e as Map<String, dynamic>)).toList();

    }
    on DioException {
      rethrow;
    }
  }
     Future<TaskDetailModel> getTaskDetail(int id) async {
  try {
    final response = await dio.get('${ApiConstants.tasks}/$id');
    return TaskDetailModel.fromJson(response.data as Map<String, dynamic>);
  } on DioException {
    rethrow;
  }
}

     Future<void> updateTask(int id, Map<String, dynamic> data) async {
        try {
           await dio.put('${ApiConstants.tasks}/$id', data: data);
      } on DioException {
       
        rethrow;
       }
     }
     Future<void> addComment(int id, String comment) async{
      await dio.post(
        ApiConstants.taskComment(id),
        data: {'comment': comment}
      );
     }
     Future<void> createTask (Map<String, dynamic> data) async{
      await dio.post(ApiConstants.tasks, data: data);
 
     }
  }