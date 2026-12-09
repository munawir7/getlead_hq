import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';

/// The names shown for a task's status, priority and category.
///
/// The board, the filters, the dropdowns and the badges all read them from
/// here, so a name is changed in one place only.
abstract final class TaskLabels {
  /// Status name: board column, filter, dropdown.
  static String status(TaskStatus status) => switch (status) {
    TaskStatus.pending => AppStrings.statusPending,
    TaskStatus.inProgress => AppStrings.statusInProgress,
    TaskStatus.blocked => AppStrings.statusBlocked,
    TaskStatus.done => AppStrings.statusDone,
  };

  /// Status name on the coloured pill (spelt like the web pill).
  static String statusBadge(TaskStatus status) => status == TaskStatus.inProgress
      ? AppStrings.statusInProgressBadge
      : TaskLabels.status(status);

  /// Priority values the API uses, highest first.
  static const List<String> priorities = TaskPriority.values;

  /// Priority name; an unknown value is shown as Normal.
  static String priority(String priority) => switch (priority) {
    'urgent' => AppStrings.priorityUrgent,
    'high' => AppStrings.priorityHigh,
    'low' => AppStrings.priorityLow,
    _ => AppStrings.priorityNormal,
  };

  /// Status value → name, in board order (for dropdowns).
  static final Map<TaskStatus, String> statusItems = {
    for (final s in TaskStatus.values) s: status(s),
  };

  /// Priority value → name, highest first (for dropdowns).
  static final Map<String, String> priorityItems = {for (final p in priorities) p: priority(p)};

  /// Category name: a known value from [categoryItems], otherwise the
  /// value with a capital first letter ("customer success" → "Customer success").
  static String category(String category) {
    final known = categoryItems[category.toLowerCase()];
    if (known != null) return known;
    final text = category.replaceAll('_', ' ').trim();
    return text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
  }

  /// Category value → name (Create task).
  static const Map<String, String> categoryItems = {
    'sales': AppStrings.categorySales,
    'development': AppStrings.categoryDevelopment,
    'support': AppStrings.categorySupport,
    'hr': AppStrings.categoryHr,
    'finance': AppStrings.categoryFinance,
    'operations': AppStrings.categoryOperations,
    'other': AppStrings.categoryOther,
  };
}
