import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:getlead_hq/core/widgets/app_skeleton.dart';
import 'package:getlead_hq/features/staff/presentation/widgets/staff_skeletons.dart';
import 'package:getlead_hq/features/assets/presentation/widgets/my_assets_widgets.dart';
import 'package:getlead_hq/features/tasks/domain/entities/dashboard_summary_entity.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_detail_entity.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';
import 'package:getlead_hq/features/tasks/domain/repositories/dashboard_repository.dart';
import 'package:getlead_hq/features/tasks/domain/repositories/tasks_repository.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/create_task_usecase.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/get_my_summary_usecase.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/get_tasks_usecase.dart';
import 'package:getlead_hq/features/tasks/presentation/pages/my_tasks_page.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/dashboard_provider.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/tasks_provider.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_board_skeleton.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_summary_card.dart';

/// Answers only when the test completes [tasks] / [summary].
class _SlowTasks implements TasksRepository {
  final tasks = Completer<List<TaskEntity>>();

  @override
  Future<List<TaskEntity>> getTasks({int page = 1, int limit = 20, String? status}) => tasks.future;

  @override
  Future<TaskDetailEntity> getTaskDetail(int id) => throw UnimplementedError();

  @override
  Future<void> addComment(int id, String comment) async {}

  @override
  Future<void> createTask(Map<String, dynamic> data) async {}

  @override
  Future<void> updateTask(int id, Map<String, dynamic> data) async {}
}

class _SlowSummary implements DashboardRepository {
  final summary = Completer<DashboardSummaryEntity>();

  @override
  Future<DashboardSummaryEntity> getMySummary() => summary.future;
}

void _smallPhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 1.3;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void main() {
  testWidgets('My Tasks shows skeletons while loading, then the real board', (tester) async {
    _smallPhone(tester);
    final tasks = _SlowTasks();
    final summary = _SlowSummary();

    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DashboardProvider(GetMySummaryUseCase(summary))),
        ChangeNotifierProvider(create: (_) => TasksProvider(GetTasksUsecase(tasks), CreateTaskUseCase(tasks))),
      ],
      child: const MaterialApp(home: Scaffold(body: MyTasksPage())),
    ));
    // The very first frame (before any request starts) is already a skeleton.
    expect(find.byType(TaskBoardSkeleton), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(TaskBoardSkeleton), findsOneWidget);
    expect(find.byType(AppShimmer), findsWidgets);
    // Each of the four summary cards is one full shimmering box, the same
    // size as the card (no fake "0").
    final boxes = find.descendant(of: find.byType(TaskSummaryCard), matching: find.byType(AppSkeletonBox));
    expect(boxes, findsNWidgets(4));
    for (var i = 0; i < 4; i++) {
      expect(tester.getSize(boxes.at(i)), tester.getSize(find.byType(TaskSummaryCard).at(i)));
    }
    expect(find.byType(CircularProgressIndicator), findsNothing);

    summary.summary.complete(const DashboardSummaryEntity(tasksOpen: 1, tasksOverdue: 2, tasksCompletedWeek: 3));
    tasks.tasks.complete([]);
    await tester.pumpAndSettle();

    expect(find.byType(TaskBoardSkeleton), findsNothing);
    expect(find.byType(AppShimmer), findsNothing);
    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('2'), findsOneWidget); // overdue
  });

  testWidgets('every skeleton fits a small phone with a 130% font', (tester) async {
    _smallPhone(tester);
    final skeletons = <Widget>[
      const TaskBoardSkeleton(),
      const MyAssetsSkeleton(),
      const AppListSkeleton(cards: 3, rows: 2),
      for (final layout in StaffSkeletonLayout.values) StaffSkeleton(layout),
    ];

    for (final skeleton in skeletons) {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: SingleChildScrollView(padding: const EdgeInsets.all(24), child: skeleton)),
      ));
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull, reason: '${skeleton.runtimeType}');
    }
  });

  testWidgets('no shimmer movement when the phone asks for no animations', (tester) async {
    await tester.pumpWidget(const MediaQuery(
      data: MediaQueryData(disableAnimations: true),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: AppShimmer(child: AppSkeletonBox(width: 100)),
      ),
    ));
    // Settles at once: nothing keeps animating.
    await tester.pumpAndSettle();
    expect(find.byType(AppSkeletonBox), findsOneWidget);
  });
}
