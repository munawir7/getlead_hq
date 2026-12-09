import 'package:flutter_test/flutter_test.dart';

import 'package:getlead_hq/features/tasks/data/models/task_model.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';

/// The Status and Priority filters compare exact values, so whatever
/// spelling the API sends must become one of the app's own values.
void main() {
  group('TaskStatus.fromApi', () {
    test('accepts any case, spaces or dashes', () {
      for (final v in ['in_progress', 'In Progress', 'IN-PROGRESS', ' in progress ']) {
        expect(TaskStatus.fromApi(v), TaskStatus.inProgress, reason: v);
      }
      for (final v in ['done', 'Done', 'completed', 'Completed']) {
        expect(TaskStatus.fromApi(v), TaskStatus.done, reason: v);
      }
      expect(TaskStatus.fromApi('Blocked'), TaskStatus.blocked);
      expect(TaskStatus.fromApi('Pending'), TaskStatus.pending);
    });

    test('unknown or missing counts as pending', () {
      expect(TaskStatus.fromApi(null), TaskStatus.pending);
      expect(TaskStatus.fromApi('something'), TaskStatus.pending);
    });
  });

  group('TaskPriority.fromApi', () {
    test('accepts any case and spaces', () {
      expect(TaskPriority.fromApi('Urgent'), TaskPriority.urgent);
      expect(TaskPriority.fromApi(' HIGH '), TaskPriority.high);
      expect(TaskPriority.fromApi('Low'), TaskPriority.low);
    });

    test('medium, unknown or missing counts as normal', () {
      expect(TaskPriority.fromApi('Medium'), TaskPriority.normal);
      expect(TaskPriority.fromApi('Normal'), TaskPriority.normal);
      expect(TaskPriority.fromApi(null), TaskPriority.normal);
    });
  });

  test('TaskModel reads capitalised API values as filter values', () {
    final task = TaskModel.fromJson({
      'id': 1,
      'title': 'Sample task',
      'status': 'In Progress',
      'priority': 'High',
    });
    expect(task.status.apiValue, 'in_progress');
    expect(task.priority, 'high');
  });
}
