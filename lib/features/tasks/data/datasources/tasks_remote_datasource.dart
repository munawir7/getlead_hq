import 'package:dio/dio.dart';
import 'package:getlead_hq/core/constants/api_constants.dart';
import 'package:getlead_hq/core/network/safe_api_call.dart';
import '../models/task_detail_model.dart';
import '../models/task_model.dart';

class TasksRemoteDatasource {
  final Dio dio;

  TasksRemoteDatasource(this.dio);

  Future<List<TaskModel>> getTasks({
    int page = 1,
    int limit = 20,
    String? status,
  }) {
    return safeApiCall(() async {
      final response = await dio.get(
        ApiConstants.tasks,
        queryParameters: {
          'page': page,
          'limit': limit,
          if (status != null) 'status': status,
        },
      );

      final list = response.data['tasks'] as List? ?? [];
      return list
          .map((e) => TaskModel.fromJson(e as Map<String, dynamic>))
          .toList();
    });
  }

  Future<TaskDetailModel> getTaskDetail(int id) {
    return safeApiCall(() async {
      final response = await dio.get('${ApiConstants.tasks}/$id');
      return TaskDetailModel.fromJson(response.data as Map<String, dynamic>);
    });
  }

  Future<void> updateTask(int id, Map<String, dynamic> data) {
    return safeApiCall(() => dio.put('${ApiConstants.tasks}/$id', data: data));
  }

  Future<void> addComment(int id, String comment) {
    return safeApiCall(
      () => dio.post(ApiConstants.taskComment(id), data: {'comment': comment}),
    );
  }

  Future<void> createTask(Map<String, dynamic> data) {
    return safeApiCall(() => dio.post(ApiConstants.tasks, data: data));
  }
}
