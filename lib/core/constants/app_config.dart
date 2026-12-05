/// App-wide switches.
abstract final class AppConfig {
  /// Staff tab: everything is live (profile, attendance, leave, change PIN),
  /// so no sample-data banner.
  static const bool useStaffSampleData = false;

  /// Daily report reminder time (24 h): 6:15 PM, if checked in today and
  /// today's report is not submitted yet (15 minutes before the portal
  /// stops accepting reports at 6:30 PM).
  static const int reportReminderHour = 18;
  static const int reportReminderMinute = 15;
}
