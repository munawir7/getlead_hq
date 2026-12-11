import 'package:flutter_test/flutter_test.dart';

import 'package:getlead_hq/features/tasks/domain/entities/task_detail_entity.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';
import 'package:getlead_hq/features/tasks/domain/repositories/tasks_repository.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/create_task_usecase.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/get_tasks_usecase.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/tasks_provider.dart';

class _Repo implements TasksRepository {
  @override
  Future<List<TaskEntity>> getTasks({int page = 1, int limit = 20, String? status}) async => [
    for (final (id, s, p) in [
      (1, TaskStatus.pending, 'high'),
      (2, TaskStatus.pending, 'normal'),
      (3, TaskStatus.pending, 'normal'),
      (4, TaskStatus.pending, 'normal'),
      (5, TaskStatus.inProgress, 'urgent'),
      (6, TaskStatus.blocked, 'high'),
      (7, TaskStatus.done, 'normal'),
      (8, TaskStatus.done, 'low'),
      (9, TaskStatus.done, 'low'),
    ])
      TaskEntity(
        id: id,
        title: 'Task $id',
        description: null,
        priority: p,
        status: s,
        dueDate: null,
        category: 'other',
        assigneeName: 'Test User',
        creatorName: 'Test User',
        createdAt: DateTime(2026, 11, 1),
      ),
  ];

  @override
  Future<TaskDetailEntity> getTaskDetail(int id) => throw UnimplementedError();
  @override
  Future<void> updateTask(int id, Map<String, dynamic> data) async {}
  @override
  Future<void> addComment(int id, String comment) async {}
  @override
  Future<void> createTask(Map<String, dynamic> data) async {}
}

/// 9 tasks: 4 pending, 1 in progress, 1 blocked, 3 done.
void main() {
  late TasksProvider provider;

  setUp(() async {
    final repo = _Repo();
    provider = TasksProvider(GetTasksUsecase(repo), CreateTaskUseCase(repo));
    await provider.loadTasks();
  });

  test('counts per status for "Tasks by status" and the tiles', () {
    expect(provider.totalCount, 9);
    expect(provider.countFor(TaskStatus.pending), 4);
    expect(provider.countFor(TaskStatus.inProgress), 1);
    expect(provider.countFor(TaskStatus.blocked), 1);
    expect(provider.doneCount, 3);
    expect(provider.inProgressCount, 1);
    expect(provider.overdueCount, 0); // these tasks have no due date
  });

  test('each status screen gets only its own tasks', () {
    for (final status in TaskStatus.values) {
      final list = provider.tasksWithStatus(status);
      expect(list, hasLength(provider.countFor(status)));
      expect(list.every((t) => t.status == status), isTrue);
    }
  });

  test('a status screen can filter by priority', () {
    expect(provider.tasksWithStatus(TaskStatus.pending, priority: 'high').map((t) => t.id), [1]);
    expect(provider.tasksWithStatus(TaskStatus.done, priority: 'low'), hasLength(2));
    expect(provider.tasksWithStatus(TaskStatus.blocked, priority: 'urgent'), isEmpty);
  });

  test('a status screen can search within its tasks', () {
    expect(provider.tasksWithStatus(TaskStatus.pending, query: 'task 3').map((t) => t.id), [3]);
    // Task 7 is done, so the Pending screen does not find it.
    expect(provider.tasksWithStatus(TaskStatus.pending, query: 'Task 7'), isEmpty);
  });

  test('My Tasks search finds tasks of any status', () {
    expect(provider.searchResults, isEmpty); // nothing typed
    provider.search('Task 7');
    expect(provider.searchResults.map((t) => t.id), [7]);
    provider.search('  ');
    expect(provider.searchResults, isEmpty);
  });
}
