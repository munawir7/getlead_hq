import 'package:getlead_hq/features/tasks/domain/repositories/tasks_repository.dart';

/// Adds a comment to a task. The comment is trimmed; an empty one is
/// not sent (see [canPost]).
class AddCommentUseCase {
  final TasksRepository repository;

  const AddCommentUseCase(this.repository);

  /// A comment needs some text (spaces only do not count).
  static bool canPost(String text) => text.trim().isNotEmpty;

  Future<void> call(int id, String comment) => repository.addComment(id, comment.trim());
}
