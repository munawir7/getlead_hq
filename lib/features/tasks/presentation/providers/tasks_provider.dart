import 'package:flutter/foundation.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/session/safe_change_notifier.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/create_task_usecase.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/get_tasks_usecase.dart';

/// My Tasks: the task list, search, status / priority filters and
/// "Create task". Search and filters run on the phone over the loaded list.
class TasksProvider extends ChangeNotifier with SafeChangeNotifier {
  final GetTasksUsecase getTasksUsecase;
  final CreateTaskUseCase createTaskUseCase;

  TasksProvider(this.getTasksUsecase, this.createTaskUseCase);

  // ---- State ----

  List<TaskEntity> _allTasks = [];
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _errorMessage;

  bool _isCreating = false;
  String? _actionError;

  String _searchQuery = '';

  /// Selected API status values ("pending", "in_progress"...).
  /// Empty = all statuses (the default, like the web).
  final Set<String> _selectedStatuses = {};

  /// Selected priorities ("urgent", "high"...). Empty = all.
  final Set<String> _selectedPriorities = {};

  // ---- Getters ----

  bool get isLoading => _isLoading;

  /// True once the task list has loaded at least once.
  bool get hasLoaded => _hasLoaded;
  String? get errorMessage => _errorMessage;

  bool get isCreating => _isCreating;

  /// Reason the last create action failed, safe to show to the user.
  String? get actionError => _actionError;

  /// The search box text, trimmed ('' = no search).
  String get searchQuery => _searchQuery.trim();

  /// The search box text as typed, so the box can start with it when the
  /// tab is opened again.
  String get searchText => _searchQuery;
  Set<String> get selectedStatuses => _selectedStatuses;
  Set<String> get selectedPriorities => _selectedPriorities;

  /// "Clear all" is shown only when the user has chosen a filter.
  bool get hasActiveFilters => _selectedStatuses.isNotEmpty || _selectedPriorities.isNotEmpty;

  /// The tasks that match the search and the filters.
  List<TaskEntity> get tasks {
    final query = searchQuery.toLowerCase();
    return _allTasks.where((t) {
      final matchesSearch =
          query.isEmpty ||
          t.title.toLowerCase().contains(query) ||
          t.assigneeName.toLowerCase().contains(query);
      final matchesStatus =
          _selectedStatuses.isEmpty || _selectedStatuses.contains(t.status.apiValue);
      final matchesPriority =
          _selectedPriorities.isEmpty || _selectedPriorities.contains(t.priority);
      return matchesSearch && matchesStatus && matchesPriority;
    }).toList();
  }

  /// Filtered tasks split into board columns, in web order.
  /// No status filter: all four columns (an empty one shows "—").
  /// With a status filter: only the chosen statuses' columns, so the
  /// board visibly changes when a filter is picked.
  Map<TaskStatus, List<TaskEntity>> get tasksByStatus {
    final visible = tasks;
    return {
      for (final status in TaskStatus.values)
        if (_selectedStatuses.isEmpty || _selectedStatuses.contains(status.apiValue))
          status: visible.where((t) => t.status == status).toList(),
    };
  }

  /// Total tasks loaded, before search and filters.
  int get totalCount => _allTasks.length;

  /// Past the due date and not done (the "Overdue" tile).
  int get overdueCount => _allTasks.where((t) => t.isOverdue).length;

  /// Done tasks (the "Completed" tile, the same number as the Done column).
  int get doneCount => _allTasks.where((t) => t.status == TaskStatus.done).length;

  int get inProgressCount => _allTasks.where((t) => t.status == TaskStatus.inProgress).length;

  int get dueTodayCount {
    final now = DateTime.now();
    return _allTasks.where((t) => t.isDueToday(now)).length;
  }

  // ---- Loading ----

  /// Loads the tasks. [silent]: a background refresh with no spinner,
  /// and a failure keeps the old list instead of showing an error.
  Future<void> loadTasks({bool silent = false}) async {
    if (!silent) _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allTasks = await getTasksUsecase();
      _hasLoaded = true;
    } catch (e) {
      if (!silent) _errorMessage = AppException.messageOf(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ---- Search and filters ----

  void search(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void toggleStatus(String status) {
    if (!_selectedStatuses.add(status)) _selectedStatuses.remove(status);
    notifyListeners();
  }

  void togglePriority(String priority) {
    if (!_selectedPriorities.add(priority)) _selectedPriorities.remove(priority);
    notifyListeners();
  }

  /// Back to the default: all statuses and priorities.
  void clearFilters() {
    _selectedPriorities.clear();
    _selectedStatuses.clear();
    notifyListeners();
  }

  // ---- Create ----

  /// Creates a task, then reloads the list. The rules (required title,
  /// what is sent) are in [CreateTaskUseCase].
  Future<bool> createTask({
    required String title,
    String? description,
    required String priority,
    required String category,
    DateTime? dueDate,
  }) async {
    // A second tap while saving must not create the task twice.
    if (_isCreating) return false;

    _isCreating = true;
    _actionError = null;
    notifyListeners();

    try {
      await createTaskUseCase(
        title: title,
        description: description,
        priority: priority,
        category: category,
        dueDate: dueDate,
      );
      await loadTasks(silent: true);
      return true;
    } catch (e) {
      _actionError = AppException.messageOf(e);
      return false;
    } finally {
      _isCreating = false;
      notifyListeners();
    }
  }
}
