/// Shows the daily report reminder at a set time (a local notification).
abstract class ReportReminderScheduler {
  /// Schedules today's reminder for [at] (replaces an earlier one).
  Future<void> schedule(DateTime at);

  /// Removes today's reminder, if any.
  Future<void> cancel();

  /// True when the app was opened by tapping the reminder.
  Future<bool> wasLaunchedByReminder();
}
