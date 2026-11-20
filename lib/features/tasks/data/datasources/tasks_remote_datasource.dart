import 'package:dio/dio.dart';
import '../models/task_model.dart';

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
        '/api/tasks',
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
}