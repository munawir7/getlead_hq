import 'package:dio/dio.dart';

import 'package:getlead_hq/core/constants/api_constants.dart';
import 'package:getlead_hq/core/network/safe_api_call.dart';
import 'package:getlead_hq/core/utils/json_helper.dart';
import 'package:getlead_hq/features/daily_report/data/models/daily_report_model.dart';

class DailyReportRemoteDatasource {
  final Dio dio;

  const DailyReportRemoteDatasource(this.dio);

  /// The logged-in staff member's own reports (`GET /reports/my`):
  /// - [days]: the last N days, today included (1–90; the server default is 7);
  /// - [date]: only that day (YYYY-MM-DD).
  /// The server knows who is asking from the login token.
  Future<List<DailyReportModel>> getMyReports({int? days, String? date}) {
    return safeApiCall(() async {
      final response = await dio.get(
        ApiConstants.myReports,
        queryParameters: {
          if (date != null) 'date': date,
          if (date == null && days != null) 'days': days.clamp(1, maxDays),
        },
      );
      final body = response.data;
      final list = body is Map ? (body['reports'] ?? body['data']) : body;
      // One odd report is skipped instead of hiding all of them.
      return parseRows(list, (row) => DailyReportModel.fromJson(row, date: date));
    });
  }

  /// Longest period the server returns at once.
  static const int maxDays = 90;

  /// POST /reports. `date` (YYYY-MM-DD) is the day the report is saved on,
  /// so a missed past day can be submitted (confirmed with the backend).
  Future<void> submitReport({required String date, required Map<String, dynamic> data}) {
    return safeApiCall(() => dio.post(ApiConstants.reports, data: {'date': date, 'data': data}));
  }
}
