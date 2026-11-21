import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:getlead_hq/core/constants/api_constants.dart';
import 'package:getlead_hq/features/tasks/data/models/dashboard_summary_model.dart';

abstract class DashboardRemoteDatasource {
  Future<DashboardSummaryModel> getMySummary();

}

class DashboardRemoteDatasourceImpl implements DashboardRemoteDatasource{
  final Dio _dio;

  DashboardRemoteDatasourceImpl(this._dio);

  @override  
  Future<DashboardSummaryModel> getMySummary() async {
    try {
      final response = await _dio.get(ApiConstants.dashboardMy);
      final data = response.data as Map<String, dynamic>;

      if (data['ok'] != true){
        throw Exception(data['error'] ?? 'Could not load summary');
      } 
      return DashboardSummaryModel.fromJson(data);
    } on DioException catch (e) {
      debugPrint(
        'DASHBOARD ERROR -> type: ${e.type},'
        'status: ${e.response?.statusCode}, url: ${e.requestOptions.uri}',

      );
      final data = e.response?.data;
      if (data is Map<String, dynamic> && data['error'] != null) {
        throw Exception(data['error']);
      }
      if (e.response?.statusCode == 401) {
        throw Exception('Session expired. Please log in again.');

      }
      throw Exception('Request failed (${e.response?.statusCode}): ${e.type}');
    }
    
  }
}