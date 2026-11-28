import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/safe_api_call.dart';
import '../models/daily_report_model.dart';

class DailyReportRemoteDatasource {
  final Dio dio;

  const DailyReportRemoteDatasource(this.dio);

  /// All staff reports for one date (GET /reports/summary?date=YYYY-MM-DD).
  Future<List<DailyReportModel>> getReportsByDate(String date) {
    return safeApiCall(() async {
      final response = await dio.get(
        ApiConstants.reportsSummary,
        queryParameters: {'date': date},
      );

      final body = response.data as Map<String, dynamic>;
      final list = body['reports'] as List<dynamic>? ?? [];

      return list
          .map((item) => DailyReportModel.fromJson(
                item as Map<String, dynamic>,
                date: date,
              ))
          .toList();
    });
  }

  /// POST /reports. The `date` key still has to be confirmed with the
  /// backend developer (the Postman request only sends `data`).
  Future<void> submitReport({
    required String date,
    required String tasks,
    required String decisions,
    required String notes,
  }) {
    return safeApiCall(
      () => dio.post(
        ApiConstants.reports,
        data: {
          'date': date,
          'data': {
            'tasks': tasks,
            'decisions': decisions,
            'notes': notes,
          },
        },
      ),
    );
  }
}
