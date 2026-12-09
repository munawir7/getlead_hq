class TaskHistoryEntity {
  final int id;
  final String staffName;
  final String? newValue;
  final String action;
  final DateTime createdAt;

  const TaskHistoryEntity({
    required this.id,
    required this.staffName,
    this.newValue,
    required this.action,
    required this.createdAt,
  });
}
