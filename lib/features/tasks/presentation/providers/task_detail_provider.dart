import 'package:flutter/foundation.dart';
import 'package:getlead_hq/core/session/safe_change_notifier.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import '../../domain/entities/task_detail_entity.dart';
import '../../domain/usecases/get_task_detail_usecase.dart';
import '../../domain/usecases/update_task_usecase.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/usecases/add_comment_usecase.dart';

 class TaskDetailProvider extends ChangeNotifier with SafeChangeNotifier {
   final GetTaskDetailUsecase getTaskDetailUsecase;
   final UpdateTaskUsecase updateTaskUseCase;
   final AddCommentUseCase addCommentUseCase;
   TaskDetailProvider(
    this.getTaskDetailUsecase,
    this.updateTaskUseCase,
    this.addCommentUseCase,
    );
    bool _isPosting = false;
    bool get isPosting => _isPosting;

    /// Reason the last update or comment failed, safe to show to the user.
    String? _actionError;
    String? get actionError => _actionError;

   TaskDetailEntity? _detail;
   bool _isLoading = false;
   String? _errorMessage;

   TaskDetailEntity? get detail => _detail;
   bool get isLoading => _isLoading; 
   String? get errorMessage => _errorMessage;

   /// The task this provider is showing. One provider serves every task
   /// page, so a late answer for a task that is no longer open is dropped
   /// (it must never appear on another task's page).
   int? _taskId;

   /// Increases with every load, so only the newest answer is kept.
   int _loadId = 0;

   Future<void> loadDetail(int id, {bool silent = false}) async {
    final loadId = ++_loadId;
    // A silent refresh of another task still starts from a blank page.
    final fresh = !silent || _taskId != id;
    if (fresh) {
      _detail = null;
      _isLoading = true;
    }
    _taskId = id;
    _errorMessage = null;
    notifyListeners();

    try {
      final detail = await getTaskDetailUsecase(id);
      if (loadId != _loadId) return;
      _detail = detail;
    } catch (e) {
      if (loadId == _loadId && fresh) _errorMessage = AppException.messageOf(e);
    } finally {
      if (loadId == _loadId) {
        _isLoading = false;
        notifyListeners();
      }
    }
   }
  

   Future<bool> updateTask(
   int id, {
    TaskStatus? status,
    String? priority,
   } 
   ) async {
    final old = _detail;
    if (old == null || _taskId != id) return false;
    _actionError = null;

    _detail = TaskDetailEntity(
      task: old.task.copyWith(status: status, priority: priority), 
      comments: old.comments, 
      history: old.history);
      notifyListeners();

      try {
        await updateTaskUseCase(id, {
          if (status != null) 'status': status.apiValue,
          if (priority != null) 'priority': priority,
          });
        loadDetail(id, silent: true);
        return true;
      } catch (e) {
        _actionError = AppException.messageOf(e);
        if (_taskId == id) _detail = old;
        notifyListeners();
        return false;
      }
      
   }
   Future<bool> addComment (int id, String text) async{
       final comment = text.trim();
       if (comment.isEmpty || _isPosting) return false;

       _isPosting = true;
       _actionError = null;
       notifyListeners();

       try {
        await addCommentUseCase(id, comment);
        await loadDetail(id, silent: true);
        return true;
       } catch (e) {
        _actionError = AppException.messageOf(e);
        return false;
       } finally {
        _isPosting = false;
        notifyListeners();
       }
      }

 }