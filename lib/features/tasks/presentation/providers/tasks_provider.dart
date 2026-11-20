import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/usecases/get_tasks_usecase.dart';

class TasksProvider extends ChangeNotifier{
  final GetTasksUsecase getTasksUsecase;

  TasksProvider(this.getTasksUsecase);

  List<TaskEntity> _tasks = [];
  List<TaskEntity> _allTasks = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _selectedStatus;

  List<TaskEntity> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get selectedStatus => _selectedStatus;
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

  Future<void> loadTasks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tasks = await getTasksUsecase(status: _selectedStatus);
      if (_selectedStatus == null) {
        _allTasks = _tasks;
        }

    } catch (e) {
      debugPrint('TASK ERROR: ${e is DioException ? e.requestOptions.uri : e}');
      _errorMessage = 'Could not load tasks. Please try again.';

    } finally{
      _isLoading = false;
      notifyListeners();
    }
  }
  Future<void> changeStatus(String? status) async{
    _selectedStatus = status;
    await loadTasks();
  }
}