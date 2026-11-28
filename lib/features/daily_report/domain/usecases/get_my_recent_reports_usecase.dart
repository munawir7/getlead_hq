import '../entities/daily_report_entity.dart';
import '../repositories/daily_report_repository.dart';

class GetMyRecentReportsUseCase {
  static const int defaultDays = 7;

  final DailyReportRepository repository;

  const GetMyRecentReportsUseCase(this.repository);

  Future<List<DailyReportEntity>> call({int days = defaultDays}) =>
      repository.getMyRecentReports(days: days);
}
