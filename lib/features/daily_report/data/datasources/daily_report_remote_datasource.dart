import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/safe_api_call.dart';
import '../../../../core/utils/json_helper.dart';
import '../models/daily_report_model.dart';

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

  /// POST /reports. The `date` key still has to be confirmed with the
  /// backend developer (the Postman request only sends `data`).
  Future<void> submitReport({
    required String date,
    required Map<String, dynamic> data,
  }) {
    return safeApiCall(
      () => dio.post(
        ApiConstants.reports,
        data: {
          'date': date,
          'data': data,
        },
      ),
    );
  }
}
