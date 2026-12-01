import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:getlead_hq/core/storage/token_storage.dart';
import 'package:getlead_hq/features/home/presentation/providers/home_provider.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_detail_entity.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';
import 'package:getlead_hq/features/tasks/domain/repositories/tasks_repository.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/create_task_usecase.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/get_tasks_usecase.dart';
import 'package:getlead_hq/features/tasks/presentation/pages/add_task_page.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/tasks_provider.dart';

class _Repo implements TasksRepository {
  Map<String, dynamic>? created;

  @override
  Future<List<TaskEntity>> getTasks({int page = 1, int limit = 20, String? status}) async => [];
  @override
  Future<TaskDetailEntity> getTaskDetail(int id) => throw UnimplementedError();
  @override
  Future<void> updateTask(int id, Map<String, dynamic> data) async {}
  @override
  Future<void> addComment(int id, String comment) async {}
  @override
  Future<void> createTask(Map<String, dynamic> data) async => created = data;
}

Future<_Repo> _pump(WidgetTester tester, {required String role}) async {
  FlutterSecureStorage.setMockInitialValues({'staff_name': 'Test User', 'staff_role': role});
  tester.view.physicalSize = const Size(360, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final repo = _Repo();
  final home = HomeProvider(const TokenStorage(FlutterSecureStorage()));
  await tester.runAsync(home.start);

  await tester.pumpWidget(MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: home),
      ChangeNotifierProvider(create: (_) => TasksProvider(GetTasksUsecase(repo), CreateTaskUseCase(repo))),
    ],
    child: const MaterialApp(home: AddTaskPage()),
  ));
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  testWidgets('staff: no Project field, the task is sent without a project', (tester) async {
    final repo = await _pump(tester, role: 'junior_flutter_developer');

    expect(find.text('Project'), findsNothing);

    await tester.enterText(find.byType(TextFormField).first, 'Test task');
    await tester.tap(find.text('Create Task').last);
    await tester.pumpAndSettle();

    expect(repo.created, isNotNull);
    expect(repo.created!['project_id'], isNull);
  });

  testWidgets('admin: the Project field is shown', (tester) async {
    await _pump(tester, role: 'admin');
    expect(find.text('Project'), findsOneWidget);
  });
}
