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

Map<TaskStatus, int> _columnCounts(TasksProvider p) => {
  for (final e in p.tasksByStatus.entries) e.key: e.value.length,
};

/// The same three steps as the web screenshots (9 tasks: 4/1/1/3).
void main() {
  late TasksProvider provider;

  setUp(() async {
    final repo = _Repo();
    provider = TasksProvider(GetTasksUsecase(repo), CreateTaskUseCase(repo));
    await provider.loadTasks();
  });

  test('opens with every status: 9 tasks, no filter, no Clear all', () {
    expect(provider.tasks, hasLength(9));
    expect(provider.selectedStatuses, isEmpty);
    expect(provider.hasActiveFilters, isFalse);
    expect(_columnCounts(provider), {
      TaskStatus.pending: 4,
      TaskStatus.inProgress: 1,
      TaskStatus.blocked: 1,
      TaskStatus.done: 3,
    });
  });

  test('choosing Pending shows only the Pending column', () {
    provider.toggleStatus('pending');

    expect(provider.tasks, hasLength(4));
    expect(provider.selectedStatuses, {'pending'}); // badge "1"
    expect(provider.hasActiveFilters, isTrue); // "Clear all" visible
    // The other columns are hidden, so the board visibly changes.
    expect(_columnCounts(provider), {TaskStatus.pending: 4});
    expect(provider.totalCount, 9); // "Showing 4 of 9 tasks"
  });

  test('a priority filter keeps all four columns but only matching cards', () {
    provider.togglePriority('low');

    expect(provider.tasks, hasLength(2));
    expect(_columnCounts(provider), {
      TaskStatus.pending: 0,
      TaskStatus.inProgress: 0,
      TaskStatus.blocked: 0,
      TaskStatus.done: 2,
    });
  });

  test('summary tiles are counted from the list, ignoring filters (like the web)', () {
    provider.toggleStatus('pending');

    expect(provider.doneCount, 3); // same as the Done column with no filter
    expect(provider.inProgressCount, 1);
    expect(provider.overdueCount, 0); // these tasks have no due date
  });

  test('Pending + In progress shows both (badge 2, 5 tasks)', () {
    provider
      ..toggleStatus('pending')
      ..toggleStatus('in_progress');

    expect(provider.tasks, hasLength(5));
    expect(provider.selectedStatuses, hasLength(2));
  });

  test('Clear all goes back to every status and priority', () {
    provider
      ..toggleStatus('pending')
      ..togglePriority('high');
    expect(provider.tasks, hasLength(1));

    provider.clearFilters();
    expect(provider.tasks, hasLength(9));
    expect(provider.hasActiveFilters, isFalse);
  });

  test('unticking the last status returns to all tasks', () {
    provider
      ..toggleStatus('done')
      ..toggleStatus('done');

    expect(provider.tasks, hasLength(9));
    expect(provider.hasActiveFilters, isFalse);
  });
}
