import 'package:flutter/foundation.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/session/safe_change_notifier.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_detail_entity.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/add_comment_usecase.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/get_task_detail_usecase.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/update_task_usecase.dart';

/// Task details: load, change status / priority, add a comment.
class TaskDetailProvider extends ChangeNotifier with SafeChangeNotifier {
  final GetTaskDetailUsecase getTaskDetailUsecase;
  final UpdateTaskUsecase updateTaskUseCase;
  final AddCommentUseCase addCommentUseCase;

  TaskDetailProvider(this.getTaskDetailUsecase, this.updateTaskUseCase, this.addCommentUseCase);

  // ---- State ----

  TaskDetailEntity? _detail;
  bool _isLoading = false;
  String? _errorMessage;

  bool _isPosting = false;
  bool _isUpdating = false;
  String? _actionError;

  /// The task this provider is showing. One provider serves every task
  /// page, so a late answer for a task that is no longer open is dropped
  /// (it must never appear on another task's page).
  int? _taskId;

  /// Increases with every load, so only the newest answer is kept.
  int _loadId = 0;

  // ---- Getters ----

  TaskDetailEntity? get detail => _detail;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isPosting => _isPosting;

  /// True while a status / priority change is being saved.
  bool get isUpdating => _isUpdating;

  /// Reason the last update or comment failed, safe to show to the user.
  String? get actionError => _actionError;

  // ---- Actions ----

  /// Loads task [id]. [silent]: refresh the open task without a skeleton,
  /// and keep it on screen if the refresh fails.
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

  /// Changes the status and / or priority. The screen shows the new value
  /// at once and goes back to the old one if the server refuses.
  ///
  /// One change at a time: while [isUpdating] the controls are disabled, so
  /// a failed change can never undo another one.
  Future<bool> updateTask(int id, {TaskStatus? status, String? priority}) async {
    final old = _detail;
    if (old == null || _taskId != id || _isUpdating) return false;
    _actionError = null;
    _isUpdating = true;

    _detail = TaskDetailEntity(
      task: old.task.copyWith(status: status, priority: priority),
      comments: old.comments,
      history: old.history,
    );
    notifyListeners();

    try {
      await updateTaskUseCase(id, status: status, priority: priority);
      // Quietly reload, so the history shows the change.
      loadDetail(id, silent: true);
      return true;
    } catch (e) {
      _actionError = AppException.messageOf(e);
      // Put back only the field that was changed (a silent reload may
      // have brought newer comments in the meantime).
      final current = _detail;
      if (_taskId == id && current != null) {
        _detail = TaskDetailEntity(
          task: current.task.copyWith(
            status: status == null ? null : old.task.status,
            priority: priority == null ? null : old.task.priority,
          ),
          comments: current.comments,
          history: current.history,
        );
      }
      return false;
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }

  /// Whether [text] can be posted as a comment.
  bool canPost(String text) => AddCommentUseCase.canPost(text);

  /// Posts a comment, then reloads the task to show it.
  Future<bool> addComment(int id, String text) async {
    if (!AddCommentUseCase.canPost(text) || _isPosting) return false;

    _isPosting = true;
    _actionError = null;
    notifyListeners();

    try {
      await addCommentUseCase(id, text);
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
