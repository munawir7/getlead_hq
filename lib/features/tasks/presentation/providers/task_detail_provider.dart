
import 'package:flutter/foundation.dart';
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
    } catch (e, s) {
       debugPrint('TASK DETAIL ERROR: ${e.runtimeType} -> $e');
       debugPrint('$s');
       if (!silent) _errorMessage = 'Could not load task details. Please try again.';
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
      } catch (e, s) {
        debugPrint('TASK UPDATE ERROR: ${e.runtimeType} -> $e');
        debugPrint('$s');
        _detail = old;
        notifyListeners();
        return false;
      }
      
   }
   Future<bool> addComment (int id, String text) async{
       final comment = text.trim();
       if (comment.isEmpty) return false;

       _isPosting = true;
       notifyListeners();

       try {
        await addCommentUseCase(id, comment);
        await loadDetail(id, silent: true);
        return true;
       } catch (e,s) {
        debugPrint('ADD COMMENT ERROR: ${e.runtimeType} -> $e');
        debugPrint('$s');
        return false;
       } finally {
        _isPosting = false;
        notifyListeners();
       }
      }

 }