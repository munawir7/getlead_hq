import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/utils/validators.dart';
import 'package:getlead_hq/features/tasks/domain/repositories/tasks_repository.dart';

/// Creates a task for the logged-in staff member.
///
/// Rules:
/// - the title is required (trimmed);
/// - an empty description is sent as null;
/// - the due date is sent as YYYY-MM-DD;
/// - staff cannot assign a task or set a project (admins do that on the web).
class CreateTaskUseCase {
  final TasksRepository repository;

  const CreateTaskUseCase(this.repository);

  Future<void> call({
    required String title,
    String? description,
    required String priority,
    required String category,
    DateTime? dueDate,
  }) {
    final titleError = Validators.taskTitle(title);
    if (titleError != null) throw AppException(titleError);

    final cleanDescription = description?.trim() ?? '';
    return repository.createTask({
      'title': title.trim(),
      'description': cleanDescription.isEmpty ? null : cleanDescription,
      'assigned_to': null,
      'priority': priority,
      'due_date': dueDate?.toIso8601String().substring(0, 10),
      'category': category,
      'project_id': null,
    });
  }
}
