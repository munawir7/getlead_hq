class TaskCommentEntity {
  final int id;
  final String staffName;
  final String comment;
  final DateTime createdAt;

  const TaskCommentEntity({
    required this.id,
    required this.staffName,
    required this.comment,
    required this.createdAt,
  });
}
