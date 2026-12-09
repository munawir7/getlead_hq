import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:getlead_hq/core/widgets/app_initials_avatar.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_card.dart';

TaskEntity _task(int id, String priority) => TaskEntity(
  id: id,
  title: 'Task $id',
  description: null,
  priority: priority,
  status: TaskStatus.pending,
  dueDate: null,
  category: 'other',
  assigneeName: 'Munawir C',
  creatorName: 'Munawir C',
  createdAt: DateTime(2026, 11, 1),
);

void main() {
  testWidgets('MC avatar is in one straight line on every card', (tester) async {
    tester.view.physicalSize = const Size(360, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              for (final (i, p) in ['high', 'normal', 'low', 'urgent'].indexed)
                TaskCard(task: _task(i, p)),
            ],
          ),
        ),
      ),
    );

    final rights = find
        .byType(AppInitialsAvatar)
        .evaluate()
        .map((e) => tester.getRect(find.byWidget(e.widget)).right)
        .toSet();
    expect(rights.length, 1, reason: 'every avatar should end at the same x: $rights');
  });
}
