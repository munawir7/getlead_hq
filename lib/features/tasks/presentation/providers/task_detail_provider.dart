import 'package:flutter/foundation.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import '../../domain/entities/task_detail_entity.dart';
import '../../domain/usecases/get_task_detail_usecase.dart';
import '../../domain/usecases/update_task_usecase.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/usecases/add_comment_usecase.dart';

 class TaskDetailProvider extends ChangeNotifier{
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

   Future<void> loadDetail(int id, {bool silent = false}) async {
    if (!silent){
    _detail = null;
    _isLoading = true;
    }
    _errorMessage = null;
    notifyListeners();

    try {
      _detail = await getTaskDetailUsecase(id);
    } catch (e) {
       if (!silent) _errorMessage = AppException.messageOf(e);
    }finally {
      _isLoading = false;
      notifyListeners();
    }
   }
  

   Future<bool> updateTask(
   int id, {
    TaskStatus? status,
    String? priority,
   } 
   ) async {
    final old = _detail;
    if (old == null) return false;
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
        _detail = old;
        notifyListeners();
        return false;
      }
      
   }
   Future<bool> addComment (int id, String text) async{
       final comment = text.trim();
       if (comment.isEmpty) return false;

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