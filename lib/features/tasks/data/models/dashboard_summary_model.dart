import 'package:getlead_hq/features/tasks/domain/entities/dashboard_summary_entity.dart';

class DashboardSummaryModel extends DashboardSummaryEntity {
  const DashboardSummaryModel({
    required super.tasksOpen,
    required super.tasksOverdue,
    required super.tasksCompletedWeek,
  });

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json){
    return DashboardSummaryModel(
      tasksOpen: (json['tasks_open'] as num?)?.toInt() ?? 0,
      tasksOverdue: (json['tasks_overdue'] as num?)?.toInt() ?? 0, 
      tasksCompletedWeek: (json['tasks_completed_week'] as num?)?.toInt() ?? 0
      );
  }


}