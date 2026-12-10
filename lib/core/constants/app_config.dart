/// App-wide switches.
abstract final class AppConfig {
  /// Staff tab: everything is live (profile, attendance, leave, change PIN),
  /// so no sample-data banner.
  static const bool useStaffSampleData = false;
}
