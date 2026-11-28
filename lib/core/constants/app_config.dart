/// App-wide switches.
abstract final class AppConfig {
  /// The HR Staff Section API is not connected yet. While this is true the
  /// Staff tab uses sample data and shows a "Sample data" banner.
  /// Set to false once the real StaffApiDatasource is wired in main.dart.
  static const bool useStaffSampleData = true;

  /// Same for the Assets tab (no Assets API in the Postman collection yet).
  static const bool useAssetSampleData = true;
}
