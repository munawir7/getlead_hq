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
import 'package:getlead_hq/features/tasks/presentation/pages/task_list_page.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/task_detail_provider.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/tasks_provider.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_board_empty.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_card.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_search_result.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_status_list.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_summary_card.dart';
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

TaskEntity _task(int id, TaskStatus status, {String priority = 'normal'}) => TaskEntity(
  id: id,
  title: 'Task $id',
  description: null,
  priority: priority,
  status: status,
  dueDate: null,
  category: 'other',
  assigneeName: 'Test User',
  creatorName: 'Test User',
  createdAt: DateTime(2026, 11, 1),
);

/// One task per status.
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
    testWidgets('shows the four tiles and each status with its tasks', (tester) async {
      await _pump(tester, _FakeTasksRepository(tasks: _boardTasks), const MyTasksPage());

      expect(find.byType(TaskSummaryCard), findsNWidgets(4));
      expect(find.text(AppStrings.completedTile), findsOneWidget);
      expect(find.byType(TaskStatusList), findsOneWidget);
      for (final title in ['Task 11', 'Task 12', 'Task 13']) {
        expect(find.widgetWithText(TaskCard, title, skipOffstage: false), findsOneWidget);
      }
      // Done tasks are not listed on the home page (side menu).
      expect(find.text('Task 14', skipOffstage: false), findsNothing);
    });

    testWidgets('at most three tasks per status, then "View all N tasks"', (tester) async {
      final pending = [for (var i = 1; i <= 5; i++) _task(30 + i, TaskStatus.pending)];
      await _pump(tester, _FakeTasksRepository(tasks: pending), const MyTasksPage());

      expect(find.byType(TaskCard, skipOffstage: false), findsNWidgets(3));
      expect(find.text('Task 34', skipOffstage: false), findsNothing);

      final viewAll = find.text(AppStrings.viewAllTasks(5), skipOffstage: false);
      await tester.ensureVisible(viewAll);
      await tester.tap(viewAll);
      await tester.pumpAndSettle();
      expect(find.byType(TaskListPage), findsOneWidget);
      expect(find.text(AppStrings.taskCount(5)), findsOneWidget);
    });

    testWidgets('"View all" in a section opens that status screen', (tester) async {
      await _pump(tester, _FakeTasksRepository(tasks: _boardTasks), const MyTasksPage());

      // Sections are Pending, In progress, Blocked: the third "View all".
      final viewAll = find.text(AppStrings.viewAll, skipOffstage: false).at(2);
      await tester.ensureVisible(viewAll);
      await tester.tap(viewAll);
      await tester.pumpAndSettle();

      expect(find.byType(TaskListPage), findsOneWidget);
      expect(find.text(AppStrings.blockedTasksTitle), findsOneWidget);
      expect(find.text('Task 13'), findsOneWidget);
      expect(find.text('Task 11'), findsNothing);
    });

    testWidgets('an empty status says so and has no View all', (tester) async {
      await _pump(
        tester,
        _FakeTasksRepository(tasks: [_task(11, TaskStatus.pending)]),
        const MyTasksPage(),
      );

      expect(find.text(AppStrings.noTasksInStatus, skipOffstage: false), findsNWidgets(2));
      expect(find.text(AppStrings.viewAll, skipOffstage: false), findsOneWidget);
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
      expect(find.byType(TaskStatusList), findsOneWidget);
    });

    testWidgets('no tasks: one friendly message with Add task', (tester) async {
      await _pump(tester, _FakeTasksRepository(), const MyTasksPage());

      expect(find.byType(TaskBoardEmpty), findsOneWidget);
      expect(find.text(AppStrings.noTasksYet), findsOneWidget);
      expect(find.byType(TaskStatusList), findsNothing);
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

    testWidgets('shows matching tasks of any status, then the status list again', (tester) async {
      await _pump(tester, _FakeTasksRepository(tasks: _boardTasks), const MyTasksPage());

      await tester.enterText(searchBox(), 'Task 14'); // a done task
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.searchResultCount(1, 'Task 14')), findsOneWidget);
      expect(find.widgetWithText(TaskCard, 'Task 14'), findsOneWidget);
      expect(find.byType(TaskStatusList), findsNothing);

      await tester.enterText(searchBox(), '');
      await tester.pumpAndSettle();
      expect(find.byType(TaskStatusList), findsOneWidget);
    });

    testWidgets('nothing found: one clear message', (tester) async {
      await _pump(tester, _FakeTasksRepository(tasks: _boardTasks), const MyTasksPage());

      await tester.enterText(searchBox(), 'zzz');
      await tester.pumpAndSettle();

      expect(find.byType(TaskNoResults), findsOneWidget);
      expect(find.text(AppStrings.noSearchResults('zzz')), findsOneWidget);
    });

    testWidgets('scrolling hides the keyboard', (tester) async {
      await _pump(tester, _FakeTasksRepository(tasks: _boardTasks), const MyTasksPage());

      final scroll = tester.widget<SingleChildScrollView>(find.byType(SingleChildScrollView).first);
      expect(scroll.keyboardDismissBehavior, ScrollViewKeyboardDismissBehavior.onDrag);
    });
  });

  group('Status screens', () {
    testWidgets('long text and large font fit on a small phone', (tester) async {
      await _pump(
        tester,
        _FakeTasksRepository(tasks: [_longTask]),
        const TaskListPage(status: TaskStatus.pending),
      );
      expect(find.textContaining('Prepare the quarterly'), findsWidgets);
    });

    testWidgets('Done screen lists only done tasks', (tester) async {
      await _pump(
        tester,
        _FakeTasksRepository(tasks: _boardTasks),
        const TaskListPage(status: TaskStatus.done),
      );

      expect(find.text(AppStrings.doneTasksTitle), findsOneWidget);
      expect(find.text(AppStrings.taskCount(1)), findsOneWidget);
      expect(find.text('Task 14'), findsOneWidget);
      expect(find.text('Task 11'), findsNothing);
    });

    testWidgets('search and priority chips on a status screen', (tester) async {
      final tasks = [
        _task(21, TaskStatus.pending),
        _task(22, TaskStatus.pending),
        _task(23, TaskStatus.pending, priority: 'urgent'),
      ];
      await _pump(
        tester,
        _FakeTasksRepository(tasks: tasks),
        const TaskListPage(status: TaskStatus.pending),
      );
      expect(find.text(AppStrings.taskCount(3)), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, AppStrings.priorityUrgent));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.filterResultCount(1, 3)), findsOneWidget);
      expect(find.text('Task 23'), findsOneWidget);
      expect(find.text('Task 21'), findsNothing);

      await tester.tap(find.widgetWithText(ChoiceChip, AppStrings.allPriorities));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Task 22');
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.searchResultCount(1, 'Task 22')), findsOneWidget);
      expect(find.text('Task 21'), findsNothing);
    });

    testWidgets('hundreds of tasks: cards are built only as they scroll in', (tester) async {
      final many = [for (var i = 1; i <= 300; i++) _task(1000 + i, TaskStatus.pending)];
      await _pump(
        tester,
        _FakeTasksRepository(tasks: many),
        const TaskListPage(status: TaskStatus.pending),
      );

      expect(find.text(AppStrings.taskCount(300)), findsOneWidget);
      expect(find.byType(TaskCard).evaluate().length, lessThan(20));
    });

    testWidgets('no tasks with this status: a friendly message', (tester) async {
      await _pump(
        tester,
        _FakeTasksRepository(tasks: [_task(11, TaskStatus.pending)]),
        const TaskListPage(status: TaskStatus.done),
      );

      expect(find.text(AppStrings.noStatusTasks(AppStrings.statusDone)), findsOneWidget);
      expect(find.byType(TextField), findsNothing); // nothing to search
    });
  });
}
