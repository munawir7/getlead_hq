import 'package:getlead_hq/features/daily_report/domain/entities/report_step.dart';
import 'package:getlead_hq/features/daily_report/domain/report_forms.dart';
import 'package:getlead_hq/features/daily_report/domain/repositories/daily_report_repository.dart';

class SubmitDailyReportUseCase {
  final DailyReportRepository repository;

  const SubmitDailyReportUseCase(this.repository);

  /// Sends the answers to [steps] (the staff member's role form). Every
  /// answer is optional, like the web: empty text is sent as "", empty
  /// numbers are left out. See ReportForms.buildData.
  Future<void> call({
    required String date,
    required List<ReportStep> steps,
    Map<String, String> values = const {},
    Map<String, List<Map<String, String>>> rows = const {},
  }) {
    return repository.submitReport(
      date: date,
      data: ReportForms.buildData(steps, values: values, rows: rows),
    );
  }
}
