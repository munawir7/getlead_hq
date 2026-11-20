class DashboardSummaryEntity {
  final int tasksOpen;
  final int tasksOverdue;
  final int tasksCompletedWeek;

  const DashboardSummaryEntity({
    required this.tasksOpen,
    required this.tasksOverdue,
    required this.tasksCompletedWeek
  });
}