import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/storage/token_storage.dart';
import 'package:getlead_hq/core/widgets/app_top_bar.dart';
import 'package:getlead_hq/features/home/presentation/providers/home_provider.dart';
import 'package:getlead_hq/features/home/presentation/widgets/home_drawer.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_detail_entity.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';
import 'package:getlead_hq/features/tasks/domain/repositories/tasks_repository.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/create_task_usecase.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/get_tasks_usecase.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/tasks_provider.dart';
import 'package:provider/provider.dart';

class _Repo implements TasksRepository {
  @override
  Future<List<TaskEntity>> getTasks({int page = 1, int limit = 20, String? status}) async => [
    for (final (id, s) in [(1, TaskStatus.pending), (2, TaskStatus.done), (3, TaskStatus.done)])
      TaskEntity(
        id: id,
        title: 'Task $id',
        description: null,
        priority: 'normal',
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

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({'staff_name': 'Test User', 'staff_role': 'staff'});
  });

  testWidgets('☰ opens the menu with the name, Done tasks count and Log out', (tester) async {
    var doneTaps = 0;
    var logoutTaps = 0;
    final key = GlobalKey<ScaffoldState>();
    final repo = _Repo();
    final tasks = TasksProvider(GetTasksUsecase(repo), CreateTaskUseCase(repo));
    await tasks.loadTasks();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => HomeProvider(const TokenStorage(FlutterSecureStorage()))..start(),
          ),
          ChangeNotifierProvider.value(value: tasks),
        ],
        child: MaterialApp(
          home: Scaffold(
            key: key,
            appBar: AppTopBar(name: 'Test User', onMenuTap: () => key.currentState!.openDrawer()),
            drawer: HomeDrawer(onDoneTasks: () => doneTaps++, onLogout: () => logoutTaps++),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(AppStrings.openMenu));
    await tester.pumpAndSettle();

    expect(find.byType(HomeDrawer), findsOneWidget);
    final drawer = find.byType(HomeDrawer);
    expect(find.descendant(of: drawer, matching: find.text('Test User')), findsOneWidget);
    expect(find.descendant(of: drawer, matching: find.text('Staff')), findsOneWidget);
    expect(find.text(AppStrings.doneTasksTitle), findsOneWidget);
    expect(find.descendant(of: drawer, matching: find.text('2')), findsOneWidget);

    await tester.tap(find.text(AppStrings.doneTasksTitle));
    await tester.tap(find.text(AppStrings.logout));
    expect(doneTaps, 1);
    expect(logoutTaps, 1);
  });
}
