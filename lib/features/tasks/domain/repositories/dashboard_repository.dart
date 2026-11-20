import 'package:getlead_hq/features/tasks/domain/entities/dashboard_summary_entity.dart';

 abstract class DashboardRepository {
  Future<DashboardSummaryEntity> getMySummary();
 }