import '../../../../core/constants/app_strings.dart';
import '../../../../core/error/app_exception.dart';
import '../repositories/daily_report_repository.dart';

class SubmitDailyReportUseCase {
  final DailyReportRepository repository;

  const SubmitDailyReportUseCase(this.repository);

  /// Business rule: "Key tasks completed today" is required.
  /// "Key decisions" and "Notes" are optional and may be empty.
  Future<void> call({
    required String date,
    required String tasks,
    String decisions = '',
    String notes = '',
  }) {
    final cleanTasks = tasks.trim();
    if (cleanTasks.isEmpty) {
      // Same message as the form, so the user always sees the real reason.
      throw const AppException(AppStrings.reportTasksRequired);
    }
    return repository.submitReport(
      date: date,
      tasks: cleanTasks,
      decisions: decisions.trim(),
      notes: notes.trim(),
    );
  }
}
