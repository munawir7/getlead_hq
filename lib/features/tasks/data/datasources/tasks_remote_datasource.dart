import 'package:dio/dio.dart';
import 'package:getlead_hq/core/constants/api_constants.dart';
import 'package:getlead_hq/core/network/safe_api_call.dart';
import 'package:getlead_hq/core/utils/json_helper.dart';
import 'package:getlead_hq/features/tasks/data/models/task_detail_model.dart';
import 'package:getlead_hq/features/tasks/data/models/task_model.dart';

class TasksRemoteDatasource {
  final Dio dio;

  TasksRemoteDatasource(this.dio);

  Future<List<TaskModel>> getTasks({int page = 1, int limit = 20, String? status}) {
    return safeApiCall(() async {
      final response = await dio.get(
        ApiConstants.tasks,
        queryParameters: {'page': page, 'limit': limit, if (status != null) 'status': status},
      );

      final data = response.data;
      // One odd task is skipped instead of hiding every task.
      return parseRows(data is Map ? data['tasks'] : null, TaskModel.fromJson);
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
    return safeApiCall(() => dio.post(ApiConstants.taskComment(id), data: {'comment': comment}));
  }

  Future<void> createTask(Map<String, dynamic> data) {
    return safeApiCall(() => dio.post(ApiConstants.tasks, data: data));
  }
}
