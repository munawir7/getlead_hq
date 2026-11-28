import '../entities/daily_report_entity.dart';
import '../repositories/daily_report_repository.dart';

class GetMyDailyReportUseCase {
  final DailyReportRepository repository;

  const GetMyDailyReportUseCase(this.repository);

  Future<DailyReportEntity?> call(String date) => repository.getMyReport(date);
}
