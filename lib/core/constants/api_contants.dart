class ApiConstants {
  ApiConstants._();

  static String baseUrl = 'https://hq.getlead.co.uk/api';

  static String login = '/auth/login';
  static String logout = '/auth/logout';
  static String me = '/auth/me';
  static String dashbourdMy = '/dashboard/my';
  static String tasks = '/tasks';
  

  static Duration connectTimeout = Duration(seconds: 30);
  static Duration receiveTimeout = Duration(seconds: 30);
}