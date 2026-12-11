import 'package:flutter/foundation.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/session/safe_change_notifier.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/create_task_usecase.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/get_tasks_usecase.dart';

/// My Tasks: every task (all pages), the summary counts, the search, each
/// status's list for its own screen, and "Create task". Search and
/// filters run on the phone over the loaded list.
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

  // ---- Getters ----

  bool get isLoading => _isLoading;

  /// True once the task list has loaded at least once.
  bool get hasLoaded => _hasLoaded;
  String? get errorMessage => _errorMessage;

  bool get isCreating => _isCreating;

  /// Reason the last create action failed, safe to show to the user.
  String? get actionError => _actionError;

  /// The My Tasks search box text, trimmed ('' = no search).
  String get searchQuery => _searchQuery.trim();

  /// The search box text as typed, so the box can start with it when the
  /// tab is opened again.
  String get searchText => _searchQuery;

  /// All tasks loaded (the count next to "My tasks").
  int get totalCount => _allTasks.length;

  /// Tasks matching the My Tasks search, any status.
  List<TaskEntity> get searchResults {
    final query = searchQuery.toLowerCase();
    if (query.isEmpty) return const [];
    return _allTasks.where((t) => _matches(t, query)).toList();
  }

  /// One status's tasks for its own screen, filtered by that screen's
  /// search box and priority chip ([priority] null = all). Done tasks
  /// are newest first; the others keep the server's order (like the web).
  List<TaskEntity> tasksWithStatus(TaskStatus status, {String query = '', String? priority}) {
    final q = query.trim().toLowerCase();
    final list = _allTasks
        .where(
          (t) =>
              t.status == status &&
              (priority == null || t.priority == priority) &&
              (q.isEmpty || _matches(t, q)),
        )
        .toList();
    if (status == TaskStatus.done) list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  /// How many tasks have [status] (no search or filter).
  int countFor(TaskStatus status) => _allTasks.where((t) => t.status == status).length;

  static bool _matches(TaskEntity t, String query) =>
      t.title.toLowerCase().contains(query) || t.assigneeName.toLowerCase().contains(query);

  /// Past the due date and not done (the "Overdue" tile).
  int get overdueCount => _allTasks.where((t) => t.isOverdue).length;

  /// Done tasks (the "Completed" tile and the side menu count).
  int get doneCount => countFor(TaskStatus.done);

  int get inProgressCount => countFor(TaskStatus.inProgress);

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

  // ---- Search ----

  void search(String query) {
    _searchQuery = query;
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
