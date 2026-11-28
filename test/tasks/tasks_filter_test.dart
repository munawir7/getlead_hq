import 'package:flutter_test/flutter_test.dart';

import 'package:getlead_hq/features/tasks/data/models/task_model.dart';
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

Map<TaskStatus, int> _columnCounts(TasksProvider p) =>
    {for (final e in p.tasksByStatus.entries) e.key: e.value.length};

/// The same three steps as the web screenshots (9 tasks: 4/1/1/3).
void main() {
  projectFilterTests();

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

  test('choosing Pending shows only pending (other columns 0)', () {
    provider.toggleStatus('pending');

    expect(provider.tasks, hasLength(4));
    expect(provider.selectedStatuses, {'pending'}); // badge "1"
    expect(provider.hasActiveFilters, isTrue); // "Clear all" visible
    expect(_columnCounts(provider), {
      TaskStatus.pending: 4,
      TaskStatus.inProgress: 0,
      TaskStatus.blocked: 0,
      TaskStatus.done: 0,
    });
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

TaskEntity _withProject(int id, int? projectId) => TaskEntity(
      id: id,
      title: 'Task $id',
      description: null,
      priority: 'normal',
      status: TaskStatus.pending,
      dueDate: null,
      category: 'other',
      assigneeName: 'Test User',
      creatorName: 'Test User',
      createdAt: DateTime(2026, 11, 1),
      projectId: projectId,
    );

class _ProjectRepo extends _Repo {
  @override
  Future<List<TaskEntity>> getTasks({int page = 1, int limit = 20, String? status}) async => [
        _withProject(1, 3), // Getlead V3
        _withProject(2, 3), // Getlead V3
        _withProject(3, 4), // HR - Hiring
        _withProject(4, null), // No project
      ];
}

void projectFilterTests() {
  group('Project filter (like the web)', () {
    late TasksProvider provider;

    setUp(() async {
      final repo = _ProjectRepo();
      provider = TasksProvider(GetTasksUsecase(repo), CreateTaskUseCase(repo));
      await provider.loadTasks();
    });

    test('choosing projects shows only their tasks; Clear all resets', () {
      expect(provider.tasks, hasLength(4));

      provider.toggleProject(3);
      expect(provider.tasks.map((t) => t.id), [1, 2]);
      expect(provider.hasActiveFilters, isTrue);

      provider.toggleProject(4);
      expect(provider.tasks.map((t) => t.id), [1, 2, 3]);

      provider.clearFilters();
      expect(provider.tasks, hasLength(4));
      expect(provider.selectedProjects, isEmpty);
    });

    test('a task without a project never matches a project filter', () {
      provider.toggleProject(1); // Do Verify: no tasks
      expect(provider.tasks, isEmpty);
    });
  });

  test('the task model reads project_id when the API sends it', () {
    final base = {
      'id': 1,
      'title': 'x',
      'status': 'pending',
      'created_at': '2026-11-01T00:00:00Z',
    };
    expect(TaskModel.fromJson({...base, 'project_id': 3}).projectId, 3);
    expect(TaskModel.fromJson(base).projectId, isNull);
  });
}
