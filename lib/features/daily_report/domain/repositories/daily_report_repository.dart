import '../entities/daily_report_entity.dart';

abstract class DailyReportRepository {
  /// The logged-in staff member's report for [date] (YYYY-MM-DD), or null.
  Future<DailyReportEntity?> getMyReport(String date);

  /// The logged-in staff member's reports from the last [days] days,
  /// newest first.
  Future<List<DailyReportEntity>> getMyRecentReports({required int days});

  /// Creates or updates the logged-in staff member's report for [date].
  Future<void> submitReport({
    required String date,
    required String tasks,
    required String decisions,
    required String notes,
  });
}
