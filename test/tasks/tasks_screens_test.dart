import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_comment_entity.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_detail_entity.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_history_entity.dart';
import 'package:getlead_hq/features/tasks/domain/repositories/tasks_repository.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/add_comment_usecase.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/create_task_usecase.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/get_task_detail_usecase.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/get_tasks_usecase.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/update_task_usecase.dart';
import 'package:getlead_hq/features/tasks/presentation/pages/my_tasks_page.dart';
import 'package:getlead_hq/features/tasks/presentation/pages/task_detail_page.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/task_detail_provider.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/tasks_provider.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/priority_filter_menu.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/status_filter_menu.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_board_empty.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_search_result.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_status_column.dart';
import 'package:provider/provider.dart';

const _long =
    'Prepare the quarterly onboarding presentation for the new enterprise '
    'customers including the full product walkthrough and pricing details';

final _longTask = TaskEntity(
  id: 1,
  title: _long,
  description: '$_long. $_long.',
  priority: 'urgent',
  status: TaskStatus.pending,
  dueDate: DateTime(2026, 11, 1),
  category: 'operations and customer success',
  assigneeName: 'Muhammed Abdul Rahman Kunjimoideen',
  creatorName: 'Christopher Alexander Montgomery',
  createdAt: DateTime(2026, 10, 1),
);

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

/// One task in each board column.
final _boardTasks = [
  _task(11, TaskStatus.pending),
  _task(12, TaskStatus.inProgress),
  _task(13, TaskStatus.blocked),
  _task(14, TaskStatus.done),
];

/// Behaves like the real repository but runs in memory. Set [error] to
/// simulate no internet.
class _FakeTasksRepository implements TasksRepository {
  List<TaskEntity> tasks;
  AppException? error;

  _FakeTasksRepository({this.tasks = const [], this.error});

  void _throwIfOffline() {
    final e = error;
    if (e != null) throw e;
  }

  @override
  Future<List<TaskEntity>> getTasks({int page = 1, int limit = 20, String? status}) async {
    _throwIfOffline();
    return tasks;
  }

  @override
  Future<TaskDetailEntity> getTaskDetail(int id) async {
    _throwIfOffline();
    return TaskDetailEntity(
      task: tasks.firstWhere((t) => t.id == id, orElse: () => _longTask),
      comments: [
        TaskCommentEntity(
          id: 1,
          staffName: _longTask.assigneeName,
          comment: _long,
          createdAt: DateTime(2026, 11, 2),
        ),
      ],
      history: [
        TaskHistoryEntity(
          id: 1,
          staffName: _longTask.creatorName,
          action: 'status_changed',
          newValue: 'in_progress',
          createdAt: DateTime(2026, 11, 2),
        ),
      ],
    );
  }

  @override
  Future<void> updateTask(int id, Map<String, dynamic> data) async => _throwIfOffline();

  @override
  Future<void> addComment(int id, String comment) async => _throwIfOffline();

  @override
  Future<void> createTask(Map<String, dynamic> data) async => _throwIfOffline();
}

Future<void> _pump(WidgetTester tester, _FakeTasksRepository repo, Widget home) async {
  // Small phone with the system font set to 130%.
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 1.3;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => TasksProvider(GetTasksUsecase(repo), CreateTaskUseCase(repo)),
        ),
        ChangeNotifierProvider(
          create: (_) => TaskDetailProvider(
            GetTaskDetailUsecase(repo),
            UpdateTaskUsecase(repo),
            AddCommentUseCase(repo),
          ),
        ),
      ],
      child: MaterialApp(home: Scaffold(body: home)),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('My Tasks', () {
    testWidgets('long text and large font fit on a small phone', (tester) async {
      await _pump(tester, _FakeTasksRepository(tasks: [_longTask]), const MyTasksPage());

      expect(find.textContaining('Prepare the quarterly'), findsWidgets);
    });

    testWidgets('no internet shows the message with Retry, and Retry recovers', (tester) async {
      final repo = _FakeTasksRepository(error: const AppException(AppStrings.noInternet));
      await _pump(tester, repo, const MyTasksPage());

      final retry = find.text(AppStrings.retry);
      await tester.ensureVisible(retry);
      expect(find.text(AppStrings.noInternet), findsOneWidget);

      repo
        ..error = null
        ..tasks = [_longTask];
      await tester.tap(retry);
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.noInternet), findsNothing);
      expect(find.textContaining('Prepare the quarterly'), findsWidgets);
    });

    testWidgets('no tasks: one friendly message with Add task, not four empty columns', (
      tester,
    ) async {
      await _pump(tester, _FakeTasksRepository(), const MyTasksPage());

      expect(find.byType(TaskBoardEmpty), findsOneWidget);
      expect(find.text(AppStrings.noTasksYet), findsOneWidget);
      expect(find.byType(TaskStatusColumn), findsNothing);
    });

    testWidgets('a filter that matches nothing still shows the columns', (tester) async {
      await _pump(tester, _FakeTasksRepository(tasks: _boardTasks), const MyTasksPage());
      final context = tester.element(find.byType(MyTasksPage));
      Provider.of<TasksProvider>(context, listen: false).togglePriority('urgent');
      await tester.pumpAndSettle();

      expect(find.byType(TaskBoardEmpty), findsNothing);
      expect(find.text('—', skipOffstage: false), findsNWidgets(4));
    });

    testWidgets('Status and Priority chips share one row', (tester) async {
      await _pump(tester, _FakeTasksRepository(tasks: _boardTasks), const MyTasksPage());

      final status = tester.getRect(find.byType(StatusFilterMenu));
      final priority = tester.getRect(find.byType(PriorityFilterMenu));

      // Same row, left to right, equal widths.
      expect(priority.top, status.top);
      expect(status.right, lessThan(priority.left));
      expect(priority.width, closeTo(status.width, 0.5));
    });

    testWidgets('Status filter works like the web', (tester) async {
      await _pump(tester, _FakeTasksRepository(tasks: _boardTasks), const MyTasksPage());

      // Page opens: all tasks, no "Clear all".
      expect(find.text(AppStrings.taskCount(4)), findsOneWidget);
      expect(find.text(AppStrings.clearAll), findsNothing);

      // Choose "Pending" in the Status menu.
      final statusChip = find.text('Status');
      await tester.ensureVisible(statusChip);
      await tester.pumpAndSettle();
      await tester.tap(statusChip);
      await tester.pumpAndSettle();
      // "Pending" is also a column title, so tap the menu item itself.
      final pendingItem = find.widgetWithText(CheckboxMenuButton, 'Pending');
      expect(pendingItem, findsOneWidget);
      await tester.tap(pendingItem);
      await tester.pumpAndSettle();
      await tester.tapAt(Offset.zero); // close the menu
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.taskCount(1)), findsOneWidget);
      expect(find.text(AppStrings.clearAll), findsOneWidget);

      // "Clear all" goes back to every task.
      await tester.tap(find.text(AppStrings.clearAll));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.taskCount(4)), findsOneWidget);
      expect(find.text(AppStrings.clearAll), findsNothing);
    });
  });

  group('Task details', () {
    testWidgets('long text and large font fit on a small phone', (tester) async {
      await _pump(
        tester,
        _FakeTasksRepository(tasks: [_longTask]),
        TaskDetailPage(task: _longTask),
      );

      expect(find.textContaining('Comments'), findsOneWidget);
    });

    testWidgets('description box shows when the task has a description', (tester) async {
      await _pump(
        tester,
        _FakeTasksRepository(tasks: [_longTask]),
        TaskDetailPage(task: _longTask),
      );
      expect(find.text(_longTask.description!), findsOneWidget);
    });

    // Without a description (null or only spaces): no box, no "No description".
    for (final empty in [null, '   ']) {
      testWidgets('no description box when description is ${empty == null ? 'null' : 'blank'}', (
        tester,
      ) async {
        final task = TaskEntity(
          id: 21,
          title: 'Task 21',
          description: empty,
          priority: 'normal',
          status: TaskStatus.pending,
          dueDate: null,
          category: 'other',
          assigneeName: 'Test User',
          creatorName: 'Test User',
          createdAt: DateTime(2026, 11, 1),
        );
        await _pump(tester, _FakeTasksRepository(tasks: [task]), TaskDetailPage(task: task));

        expect(find.text('Task 21'), findsOneWidget);
        expect(find.text('No description'), findsNothing);
      });
    }

    testWidgets('no internet shows Retry for comments and history', (tester) async {
      final repo = _FakeTasksRepository(
        tasks: [_longTask],
        error: const AppException(AppStrings.noInternet),
      );
      await _pump(tester, repo, TaskDetailPage(task: _longTask));

      final retry = find.text(AppStrings.retry);
      await tester.ensureVisible(retry);
      expect(find.text(AppStrings.noInternet), findsOneWidget);

      repo.error = null;
      await tester.tap(retry);
      await tester.pumpAndSettle();
      expect(find.textContaining('Comments'), findsOneWidget);
    });
  });

  group('My Tasks search', () {
    Finder searchBox() => find.byType(TextField).first;

    testWidgets('shows how many tasks match', (tester) async {
      await _pump(tester, _FakeTasksRepository(tasks: _boardTasks), const MyTasksPage());

      // No search: no count line.
      expect(find.byType(TaskSearchCount), findsNothing);

      await tester.enterText(searchBox(), 'Task 12');
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.searchResultCount(1, 'Task 12')), findsOneWidget);

      await tester.enterText(searchBox(), 'Task 1');
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.searchResultCount(4, 'Task 1')), findsOneWidget);
    });

    testWidgets('nothing found: one message instead of four empty columns', (tester) async {
      await _pump(tester, _FakeTasksRepository(tasks: _boardTasks), const MyTasksPage());

      await tester.enterText(searchBox(), 'zzz');
      await tester.pumpAndSettle();

      expect(find.byType(TaskNoResults), findsOneWidget);
      expect(find.text(AppStrings.noSearchResults('zzz')), findsOneWidget);
      expect(find.byType(TaskStatusColumn), findsNothing);

      // Emptying the box brings the board back.
      await tester.enterText(searchBox(), '');
      await tester.pumpAndSettle();
      expect(find.byType(TaskNoResults), findsNothing);
      expect(find.byType(TaskStatusColumn), findsNWidgets(4));
    });

    testWidgets('scrolling hides the keyboard', (tester) async {
      await _pump(tester, _FakeTasksRepository(tasks: _boardTasks), const MyTasksPage());

      final scroll = tester.widget<SingleChildScrollView>(find.byType(SingleChildScrollView).first);
      expect(scroll.keyboardDismissBehavior, ScrollViewKeyboardDismissBehavior.onDrag);
    });
  });
}
