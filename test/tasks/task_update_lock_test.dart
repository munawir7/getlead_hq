import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_detail_entity.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';
import 'package:getlead_hq/features/tasks/domain/repositories/tasks_repository.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/add_comment_usecase.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/get_task_detail_usecase.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/update_task_usecase.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/task_detail_provider.dart';

/// Each update waits until the test answers it.
class _Repo implements TasksRepository {
  final answers = <Completer<void>>[];

  @override
  Future<TaskDetailEntity> getTaskDetail(int id) async => TaskDetailEntity(
    task: TaskEntity(
      id: id,
      title: 'Sample task',
      description: null,
      priority: 'normal',
      status: TaskStatus.pending,
      dueDate: null,
      category: 'other',
      assigneeName: 'Test User',
      creatorName: 'Test User',
      createdAt: DateTime(2026, 11, 1),
    ),
    comments: const [],
    history: const [],
  );

  @override
  Future<void> updateTask(int id, Map<String, dynamic> data) {
    final answer = Completer<void>();
    answers.add(answer);
    return answer.future;
  }

  @override
  Future<List<TaskEntity>> getTasks({int page = 1, int limit = 20, String? status}) async => [];
  @override
  Future<void> addComment(int id, String comment) async {}
  @override
  Future<void> createTask(Map<String, dynamic> data) async {}
}

void main() {
  late _Repo repo;
  late TaskDetailProvider provider;

  setUp(() async {
    repo = _Repo();
    provider = TaskDetailProvider(
      GetTaskDetailUsecase(repo),
      UpdateTaskUsecase(repo),
      AddCommentUseCase(repo),
    );
    await provider.loadDetail(1);
  });

  test('a second change is refused while the first one is saving', () async {
    final first = provider.updateTask(1, status: TaskStatus.inProgress);
    expect(provider.isUpdating, isTrue);

    expect(await provider.updateTask(1, priority: 'high'), isFalse);
    expect(repo.answers, hasLength(1)); // nothing sent for the second

    repo.answers.single.complete();
    expect(await first, isTrue);
    expect(provider.isUpdating, isFalse);
  });

  test('a refused change puts back only its own field', () async {
    final change = provider.updateTask(1, status: TaskStatus.done);
    expect(provider.detail!.task.status, TaskStatus.done); // shown at once

    repo.answers.single.completeError(const AppException('Not allowed'));
    expect(await change, isFalse);

    expect(provider.detail!.task.status, TaskStatus.pending);
    expect(provider.detail!.task.priority, 'normal');
    expect(provider.actionError, 'Not allowed');
    expect(provider.isUpdating, isFalse);
  });
}
