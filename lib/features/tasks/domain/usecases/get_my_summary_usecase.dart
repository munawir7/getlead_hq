import 'package:getlead_hq/features/tasks/domain/entities/dashboard_summary_entity.dart';
import 'package:getlead_hq/features/tasks/domain/repositories/dashboard_repository.dart';

class GetMySummaryUseCase {
  GetMySummaryUseCase(this._repository);
  final DashboardRepository _repository;

  Future<DashboardSummaryEntity> call(){
    return _repository.getMySummary();
  }
}