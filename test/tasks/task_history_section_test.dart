import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_history_entity.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_history_section.dart';

/// History entry n was made on day n, so a bigger n is newer.
TaskHistoryEntity _entry(int n) => TaskHistoryEntity(
  id: n,
  staffName: 'Person $n',
  action: 'status_changed',
  newValue: 'done',
  createdAt: DateTime(2026, 11, n),
);

Future<void> _pump(WidgetTester tester, List<TaskHistoryEntity> history) async {
  tester.view.physicalSize = const Size(360, 1400);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 1.3;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(child: TaskHistorySection(history: history)),
      ),
    ),
  );
}

void main() {
  testWidgets('shows the latest 5, newest on top, then View all opens the rest', (tester) async {
    // Sent oldest first on purpose: the section must still put the newest on top.
    await _pump(tester, [for (var n = 1; n <= 8; n++) _entry(n)]);

    for (var n = 8; n >= 4; n--) {
      expect(find.text('Person $n changed status to Done', findRichText: true), findsOneWidget);
    }
    expect(find.text('Person 3 changed status to Done', findRichText: true), findsNothing);
    final top = tester
        .getTopLeft(find.text('Person 8 changed status to Done', findRichText: true))
        .dy;
    final fifth = tester
        .getTopLeft(find.text('Person 4 changed status to Done', findRichText: true))
        .dy;
    expect(top, lessThan(fifth));

    // The toggle sits below the 5th entry.
    final toggle = find.text(AppStrings.viewAllHistory(8));
    expect(tester.getTopLeft(toggle).dy, greaterThan(fifth));

    await tester.tap(toggle);
    await tester.pumpAndSettle();
    for (var n = 1; n <= 8; n++) {
      expect(find.text('Person $n changed status to Done', findRichText: true), findsOneWidget);
    }
    expect(
      tester.getTopLeft(find.text('Person 1 changed status to Done', findRichText: true)).dy,
      greaterThan(
        tester.getTopLeft(find.text('Person 2 changed status to Done', findRichText: true)).dy,
      ),
    );

    await tester.tap(find.text(AppStrings.showLessHistory));
    await tester.pumpAndSettle();
    expect(find.text('Person 3 changed status to Done', findRichText: true), findsNothing);
    expect(find.text(AppStrings.viewAllHistory(8)), findsOneWidget);
  });

  testWidgets('no toggle with 5 or fewer entries', (tester) async {
    await _pump(tester, [for (var n = 1; n <= 5; n++) _entry(n)]);

    expect(find.textContaining('View all history'), findsNothing);
    expect(find.text('Person 1 changed status to Done', findRichText: true), findsOneWidget);
  });

  testWidgets('empty history says so', (tester) async {
    await _pump(tester, const []);
    expect(find.text(AppStrings.noHistoryYet), findsOneWidget);
  });
}
