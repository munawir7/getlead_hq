import 'package:getlead_hq/features/daily_report/data/datasources/daily_report_remote_datasource.dart';
import 'package:getlead_hq/features/daily_report/domain/entities/daily_report_entity.dart';
import 'package:getlead_hq/features/daily_report/domain/repositories/daily_report_repository.dart';

/// The logged-in staff member's daily reports, from `GET /api/reports/my`.
/// The server picks the reports from the login token, so the app never has
/// to guess which rows are mine.
class DailyReportRepositoryImpl implements DailyReportRepository {
  final DailyReportRemoteDatasource remoteDatasource;

  const DailyReportRepositoryImpl(this.remoteDatasource);

  /// `GET /reports/my?date=YYYY-MM-DD`: my report for that day, or null.
  @override
  Future<DailyReportEntity?> getMyReport(String date) async {
    final reports = await remoteDatasource.getMyReports(date: date);
    for (final report in reports) {
      if (report.date == date) return report;
    }
    return null;
  }

  /// `GET /reports/my?days=N`: my reports from the last [days] days,
  /// newest first.
  @override
  Future<List<DailyReportEntity>> getMyRecentReports({required int days}) async {
    final reports = [...await remoteDatasource.getMyReports(days: days)];
    reports.sort((a, b) => b.date.compareTo(a.date));
    return reports;
  }

  @override
  Future<void> submitReport({required String date, required Map<String, dynamic> data}) {
    return remoteDatasource.submitReport(date: date, data: data);
  }
}
