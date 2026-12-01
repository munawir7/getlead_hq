/// App-wide switches.
abstract final class AppConfig {
  /// Staff tab: everything is live (profile, attendance, leave, change PIN),
  /// so no sample-data banner.
  static const bool useStaffSampleData = false;

  /// Assets tab: everything shown is live (overview, My Assets, All Assets
  /// for admins), so no sample-data banner.
  static const bool useAssetSampleData = false;
}
