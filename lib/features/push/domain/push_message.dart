/// A push notification from the HQ server, in the app's own terms.
///
/// The server decides what a tap opens by sending a `type` in the message
/// data ("task", "daily_report", "leave"); anything else opens the app as
/// it is. Pure Dart: no Firebase types leave the data layer.
class PushMessage {
  final String title;
  final String body;
  final PushTarget target;

  const PushMessage({required this.title, required this.body, required this.target});

  /// Builds a message from the notification text and its data fields.
  factory PushMessage.fromData({
    String? title,
    String? body,
    Map<String, dynamic> data = const {},
  }) {
    return PushMessage(
      title: title ?? data['title']?.toString() ?? '',
      body: body ?? data['body']?.toString() ?? '',
      target: PushTarget.fromApi(data['type']?.toString()),
    );
  }
}

/// The part of the app a tapped notification opens.
enum PushTarget {
  tasks,
  dailyReport,
  leave,
  none;

  /// "task" / "tasks" → tasks, "daily_report" → dailyReport, "leave" → leave.
  static PushTarget fromApi(String? type) => switch (type?.trim().toLowerCase()) {
    'task' || 'tasks' || 'task_assigned' || 'task_comment' => PushTarget.tasks,
    'daily_report' || 'report' => PushTarget.dailyReport,
    'leave' || 'leave_status' => PushTarget.leave,
    _ => PushTarget.none,
  };
}
