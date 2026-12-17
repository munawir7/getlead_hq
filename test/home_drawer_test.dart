import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:getlead_hq/core/constants/app_config.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/storage/token_storage.dart';
import 'package:getlead_hq/core/utils/app_version.dart';
import 'package:getlead_hq/core/widgets/app_top_bar.dart';
import 'package:getlead_hq/features/home/presentation/providers/home_provider.dart';
import 'package:getlead_hq/features/home/presentation/widgets/help_support_sheet.dart';
import 'package:getlead_hq/features/home/presentation/widgets/home_drawer.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_detail_entity.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';
import 'package:getlead_hq/features/tasks/domain/repositories/tasks_repository.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/create_task_usecase.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/get_tasks_usecase.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/tasks_provider.dart';
import 'package:package_info_plus/package_info_plus.dart';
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
    AppVersion.reset();
    PackageInfo.setMockInitialValues(
      appName: 'Getlead HQ',
      packageName: 'com.example.test',
      version: '1.2.3',
      buildNumber: '45',
      buildSignature: '',
    );
  });

  testWidgets('☰ opens the menu with the name, Done tasks count and Log out', (tester) async {
    var doneTaps = 0;
    var logoutTaps = 0;
    var profileTaps = 0;
    var helpTaps = 0;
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
            drawer: HomeDrawer(
              onDoneTasks: () => doneTaps++,
              onProfile: () => profileTaps++,
              onHelp: () => helpTaps++,
              onLogout: () => logoutTaps++,
            ),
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

    // Account section, header shortcut and the installed version.
    await tester.tap(find.text(AppStrings.myProfile));
    await tester.tap(find.descendant(of: drawer, matching: find.text('Test User')));
    await tester.tap(find.text(AppStrings.helpSupport));
    expect(profileTaps, 2);
    expect(helpTaps, 1);
    expect(find.text(AppStrings.appVersion('1.2.3 (45)')), findsOneWidget);
  });

  testWidgets('Help & support shows the website, privacy policy and app version', (tester) async {
    final openedUrls = <String>[];
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'launch') openedUrls.add((call.arguments as Map)['url'] as String);
      return true;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => HelpSupportSheet.show(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.helpSupport), findsOneWidget);
    expect(find.text(AppStrings.websiteHost), findsOneWidget);
    expect(find.text(AppStrings.appVersionLabel), findsOneWidget);
    expect(find.text('1.2.3 (45)'), findsOneWidget);

    await tester.tap(find.text(AppStrings.privacyPolicyLabel));
    await tester.pumpAndSettle();
    expect(openedUrls, [AppConfig.privacyPolicyUrl]);
  });
}
