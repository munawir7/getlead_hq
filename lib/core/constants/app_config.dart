/// App-wide switches.
abstract final class AppConfig {
  /// Staff tab: everything is live (profile, attendance, leave, change PIN),
  /// so no sample-data banner.
  static const bool useStaffSampleData = false;

  /// Company website, opened from Help & support.
  static const String websiteUrl = 'https://www.getleadcrm.com';
}
