/// Shows the daily report reminder at a set time (a local notification).
abstract class ReportReminderScheduler {
  /// Schedules today's reminder for [at] (replaces an earlier one).
  /// [beforeCutoff]: the reminder goes off before the portal closes at
  /// 6:30 PM, so the notification mentions the cutoff.
  Future<void> schedule(DateTime at, {required bool beforeCutoff});

  /// Removes today's reminder, if any.
  Future<void> cancel();

  /// True when the app was opened by tapping the reminder.
  Future<bool> wasLaunchedByReminder();
}
