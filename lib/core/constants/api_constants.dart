/// Server addresses and paths. Everything is `const`, so nothing can point
/// the app (and its login token) at another server while it runs.
abstract final class ApiConstants {
  static const String baseUrl = 'https://hq.getlead.co.uk/api';

  /// The web app itself (some data only has a web route so far).
  static const String siteUrl = 'https://hq.getlead.co.uk';

  /// The only host that ever receives the login token (see DioClient).
  static const String trustedHost = 'hq.getlead.co.uk';

  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String changePin = '/auth/change-pin';
  static const String me = '/auth/me';
  static const String dashboardMy = '/dashboard/my';
  static const String tasks = '/tasks';
  static String taskComment(int id) => '/tasks/$id/comment';
  static const String reports = '/reports';
  static const String reportsSummary = '/reports/summary';
  static const String myAssets = '/assets/my';
  static String assetDetail(int id) => '/assets/$id';
  static const String assets = '/assets';
  static const String staff = '/staff';
  static const String myAttendance = '/attendance/my';
  static const String checkIn = '/attendance/check-in';
  static const String checkOut = '/attendance/check-out';
  static const String leaves = '/leaves';
  static const String myLeaves = '/leaves/my';
  static String cancelLeave(int id) => '/leaves/$id/cancel';
  static const String profile = '/profile';

  /// Web route used by the web Assets page (outside /api). Full URL, so Dio
  /// does not prefix it with baseUrl.
  static const String assetsDashboard = '$siteUrl/assets/api/dashboard';

  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);
}
