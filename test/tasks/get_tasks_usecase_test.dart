import 'package:flutter_test/flutter_test.dart';

import 'package:getlead_hq/features/tasks/domain/entities/task_detail_entity.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';
import 'package:getlead_hq/features/tasks/domain/repositories/tasks_repository.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/get_tasks_usecase.dart';

TaskEntity _task(int id, TaskStatus status) => TaskEntity(
      id: id,
      title: 'Task $id',
      description: null,
      priority: 'normal',
      status: status,
      dueDate: null,
      category: 'other',
      assigneeName: 'Test User',
      creatorName: 'Test User',
      createdAt: DateTime(2026, 11, 1),
    );

/// Serves [total] tasks in pages, like `GET /api/tasks?page=&limit=`.
/// With [ignoresPage] it always sends page 1 (a server without paging).
class _PagedRepo implements TasksRepository {
  final int total;
  final bool ignoresPage;
  final List<int> requestedPages = [];

  _PagedRepo(this.total, {this.ignoresPage = false});

  @override
  Future<List<TaskEntity>> getTasks({int page = 1, int limit = 20, String? status}) async {
    requestedPages.add(page);
    final start = ((ignoresPage ? 1 : page) - 1) * limit;
    return [
      for (var id = start + 1; id <= total && id <= start + limit; id++)
        _task(id, id.isEven ? TaskStatus.inProgress : TaskStatus.pending),
    ];
  }

  @override
  Future<TaskDetailEntity> getTaskDetail(int id) => throw UnimplementedError();
  @override
  Future<void> updateTask(int id, Map<String, dynamic> data) async {}
  @override
  Future<void> addComment(int id, String comment) async {}
  @override
  Future<void> createTask(Map<String, dynamic> data) async {}
}

void main() {
  group('GetTasksUsecase loads every page (counts need all tasks)', () {
    test('45 tasks: pages 1, 2 and 3', () async {
      final repo = _PagedRepo(45);
      final tasks = await GetTasksUsecase(repo)();

      expect(tasks.length, 45);
      expect(repo.requestedPages, [1, 2, 3]);
      expect(tasks.where((t) => t.status == TaskStatus.inProgress).length, 22);
    });

    test('exactly 40 tasks: asks for page 3, gets nothing, stops', () async {
      final repo = _PagedRepo(40);
      expect((await GetTasksUsecase(repo)()).length, 40);
      expect(repo.requestedPages, [1, 2, 3]);
    });

    test('fewer than one page: a single request', () async {
      final repo = _PagedRepo(7);
      expect((await GetTasksUsecase(repo)()).length, 7);
      expect(repo.requestedPages, [1]);
    });

    test('server ignores page: no duplicates, no endless loop', () async {
      final repo = _PagedRepo(100, ignoresPage: true);
      expect((await GetTasksUsecase(repo)()).length, 20);
      expect(repo.requestedPages, [1, 2]);
    });
  });
}
