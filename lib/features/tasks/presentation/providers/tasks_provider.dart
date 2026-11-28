import 'package:flutter/foundation.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/usecases/get_tasks_usecase.dart';
import '../../domain/usecases/create_task_usecase.dart';

class TasksProvider extends ChangeNotifier{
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
  final Set<String> _selectedStatuses = {'pending'};
  Set<String> get selectedStatuses => _selectedStatuses;
  String _searchQuery = '';
  final Set<String> _selectedPriorities = {};
  Set<String> get selectedPriorities => _selectedPriorities;
  bool get hasActiveFilters =>
    _selectedPriorities.isNotEmpty ||
    !(_selectedStatuses.length == 1 && _selectedStatuses.contains('pending'));

   List<TaskEntity> get tasks {
  final query = _searchQuery.trim().toLowerCase();
  return _allTasks.where((t) {
    final matchesSearch = query.isEmpty ||
        t.title.toLowerCase().contains(query) ||
        (t.assigneeName ).toLowerCase().contains(query);
    final matchesPriority = _selectedPriorities.isEmpty ||
    _selectedPriorities.contains(t.priority);
    return _matchesStatus(t) && matchesSearch && matchesPriority;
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
  String? get selectedStatus =>
    _selectedStatuses.length == 1 ? _selectedStatuses.first : null;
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
  Map<String, int> get statusCounts => {
    'pending': _countOf(TaskStatus.pending),
    'in_progress': _countOf(TaskStatus.inProgress),
    'blocked': _countOf(TaskStatus.blocked),
    'done' : _countOf(TaskStatus.done),
  };

  int _countOf(TaskStatus status) =>
  _allTasks.where((t)=> t.status == status).length;

  String get emptyMessage {
  if (_searchQuery.trim().isNotEmpty) return 'No tasks found';
  switch (selectedStatus) {
    case 'pending':
       return 'No pending tasks';
    case 'in_progress':
       return 'No active tasks';
    case 'blocked':
       return 'No blocked tasks';
    case 'done':
       return 'No completed tasks';
    default:
       return 'No tasks found';
    }
  }

  Future<void> loadTasks({bool silent = false}) async {
    if (!silent) _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
       _allTasks = await getTasksUsecase();


    } catch (e) {
      if (!silent) _errorMessage = AppException.messageOf(e);

    } finally{
      _isLoading = false;
      notifyListeners();
    }
  }
   void changeStatus(String? status) {
  _selectedStatuses.clear();
  if (status != null) _selectedStatuses.add(status);
  notifyListeners();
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

void clearFilters() {
  _selectedPriorities.clear();
  _selectedStatuses
    ..clear()
    ..add('pending');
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
    if (cleanTitle.isEmpty) return false;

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