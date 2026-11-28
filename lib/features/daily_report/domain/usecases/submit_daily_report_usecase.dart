import '../repositories/daily_report_repository.dart';

class SubmitDailyReportUseCase {
  final DailyReportRepository repository;

  const SubmitDailyReportUseCase(this.repository);

  /// Business rule: "key tasks" is required, decisions and notes are optional.
  Future<void> call({
    required String date,
    required String tasks,
    String decisions = '',
    String notes = '',
  }) {
    final cleanTasks = tasks.trim();
    if (cleanTasks.isEmpty) {
      throw ArgumentError('Key tasks are required');
    }
    return repository.submitReport(
      date: date,
      tasks: cleanTasks,
      decisions: decisions.trim(),
      notes: notes.trim(),
    );
  }
}
