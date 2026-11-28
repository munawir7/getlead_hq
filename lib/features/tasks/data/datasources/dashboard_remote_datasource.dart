import 'package:dio/dio.dart';
import 'package:getlead_hq/core/constants/api_constants.dart';
import 'package:getlead_hq/core/network/safe_api_call.dart';
import 'package:getlead_hq/features/tasks/data/models/dashboard_summary_model.dart';

abstract class DashboardRemoteDatasource {
  Future<DashboardSummaryModel> getMySummary();
}

class DashboardRemoteDatasourceImpl implements DashboardRemoteDatasource {
  final Dio _dio;

  DashboardRemoteDatasourceImpl(this._dio);

  @override
  Future<DashboardSummaryModel> getMySummary() {
    return safeApiCall(() async {
      final response = await _dio.get(ApiConstants.dashboardMy);
      return DashboardSummaryModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    });
  }
}
