import 'package:getlead_hq/features/daily_report/domain/entities/daily_report_entity.dart';
import 'package:getlead_hq/features/daily_report/domain/repositories/daily_report_repository.dart';

class GetMyDailyReportUseCase {
  final DailyReportRepository repository;

  const GetMyDailyReportUseCase(this.repository);

  Future<DailyReportEntity?> call(String date) => repository.getMyReport(date);
}
