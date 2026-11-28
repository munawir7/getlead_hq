class ApiConstants {
  ApiConstants._();

  static String baseUrl = 'https://hq.getlead.co.uk/api';

  static String login = '/auth/login';
  static String logout = '/auth/logout';
  static String me = '/auth/me';
  static String dashboardMy = '/dashboard/my';
  static String tasks = '/tasks';
  static String taskComment(int id) => '/tasks/$id/comment';
  static String reports = '/reports';
  static String reportsSummary = '/reports/summary';
  

  static Duration connectTimeout = Duration(seconds: 30);
  static Duration receiveTimeout = Duration(seconds: 30);
}