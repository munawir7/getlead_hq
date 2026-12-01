import 'package:flutter/foundation.dart';
import 'package:getlead_hq/core/session/safe_change_notifier.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/usecases/get_tasks_usecase.dart';
import '../../domain/usecases/create_task_usecase.dart';

class TasksProvider extends ChangeNotifier with SafeChangeNotifier {
  final GetTasksUsecase getTasksUsecase;
  final CreateTaskUseCase createTaskUseCase;

  TasksProvider(this.getTasksUsecase, this.createTaskUseCase);

  bool _isCreating = false;
  bool get isCreating => _isCreating;

  /// Reason the last create action failed, safe to show to the user.
  String? _actionError;
  String? get actionError => _actionError;

 
  List<TaskEntity> _allTasks = [];
  bool _isLoading = false;
  String? _errorMessage;
  /// Empty = all statuses (the default, like the web). Selecting statuses
  /// narrows the board to only those.
  final Set<String> _selectedStatuses = {};
  Set<String> get selectedStatuses => _selectedStatuses;
  String _searchQuery = '';
  final Set<String> _selectedPriorities = {};
  Set<String> get selectedPriorities => _selectedPriorities;

  /// Project ids chosen in the "Project" filter (empty = all projects).
  final Set<int> _selectedProjects = {};
  Set<int> get selectedProjects => _selectedProjects;

  /// "Clear all" is shown only when the user has chosen a filter.
  bool get hasActiveFilters =>
      _selectedStatuses.isNotEmpty ||
      _selectedPriorities.isNotEmpty ||
      _selectedProjects.isNotEmpty;

   List<TaskEntity> get tasks {
  final query = _searchQuery.trim().toLowerCase();
  return _allTasks.where((t) {
    final matchesSearch = query.isEmpty ||
        t.title.toLowerCase().contains(query) ||
        (t.assigneeName ).toLowerCase().contains(query);
    final matchesPriority = _selectedPriorities.isEmpty ||
    _selectedPriorities.contains(t.priority);
    final matchesProject = _selectedProjects.isEmpty ||
        _selectedProjects.contains(t.projectId);
    return _matchesStatus(t) && matchesSearch && matchesPriority && matchesProject;
  }).toList();
}

bool _matchesStatus(TaskEntity t) =>
    _selectedStatuses.isEmpty ||
    _selectedStatuses.contains(_statusKey(t.status));

String _statusKey(TaskStatus s) {
  switch (s) {
    case TaskStatus.pending:
      return 'pending';
    case TaskStatus.inProgress:
      return 'in_progress';
    case TaskStatus.blocked:
      return 'blocked';
    case TaskStatus.done:
      return 'done';
  }
}
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// True once the task list has loaded at least once.
  bool _hasLoaded = false;
  bool get hasLoaded => _hasLoaded;

  /// Filtered tasks split into the four board columns, in web order.
  /// Every column is always present (an unselected status is just empty).
  Map<TaskStatus, List<TaskEntity>> get tasksByStatus {
    final visible = tasks;
    return {
      for (final status in TaskStatus.values)
        status: visible.where((t) => t.status == status).toList(),
    };
  }

  int get inProgressCount =>
  _allTasks.where((t)=> t.status == TaskStatus.inProgress).length;

  int get dueTodayCount {
    final now = DateTime.now();
    return _allTasks.where((t){
      final due = t.dueDate;
      return due != null &&
      t.status != TaskStatus.done &&
      due.year == now.year &&
      due.month == now.month &&
      due.day == now.day;
    }).length;
  }
  Future<void> loadTasks({bool silent = false}) async {
    if (!silent) _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
       _allTasks = await getTasksUsecase();
       _hasLoaded = true;


    } catch (e) {
      if (!silent) _errorMessage = AppException.messageOf(e);

    } finally{
      _isLoading = false;
      notifyListeners();
    }
  }

void toggleStatus(String status) {
  if (!_selectedStatuses.add(status)) {
    _selectedStatuses.remove(status);
  }
  notifyListeners();
}
  void search(String query) {
    _searchQuery = query;
    notifyListeners();
  }
  void togglePriority(String priority) {
  if (!_selectedPriorities.add(priority)) {
    _selectedPriorities.remove(priority);
  }
  notifyListeners();
 }

  void toggleProject(int projectId) {
    if (!_selectedProjects.add(projectId)) {
      _selectedProjects.remove(projectId);
    }
    notifyListeners();
  }

/// Back to the default: all statuses, priorities and projects.
void clearFilters() {
  _selectedPriorities.clear();
  _selectedStatuses.clear();
  _selectedProjects.clear();
  notifyListeners();
}
   
   Future<bool> createTask({
    required String title,
    String? description,
    required String priority,
    required String category,
    DateTime? dueDate,
    int? projectId,

   }) async {
    final cleanTitle = title.trim();
    // A second tap while saving must not create the task twice.
    if (cleanTitle.isEmpty || _isCreating) return false;

    _isCreating = true;
    _actionError = null;
    notifyListeners();

    try {
      await createTaskUseCase({
        'title': cleanTitle,
        'description': (description == null || description.trim().isEmpty)
        ? null
        : description.trim(),
        'assigned_to' : null,
        'priority' : priority,
        'due_date': dueDate?.toIso8601String().substring(0, 10),
        'category' : category,
        'project_id': projectId,
      });
      await loadTasks(silent: true);
      return true;
    } catch (e) {
      _actionError = AppException.messageOf(e);
      return false;

    } finally{
      _isCreating = false;
      notifyListeners();
    }
   }
}