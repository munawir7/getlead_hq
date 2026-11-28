/// Projects a task can belong to, in the order the web shows them.
///
/// Fixed list until the backend gives a projects endpoint (backend
/// question 1.3). Used by Create Task and the My Tasks "Project" filter, so
/// both always show the same projects.
abstract final class TaskProjects {
  static const Map<int, String> all = {
    1: 'Do Verify',
    3: 'Getlead V3',
    4: 'HR - Hiring',
    2: 'Moms & Wives v2',
    5: 'Sales - Collections',
    6: 'Team4fm',
  };

  /// Name for a project id, or null when unknown / no project.
  static String? nameOf(int? id) => id == null ? null : all[id];
}
