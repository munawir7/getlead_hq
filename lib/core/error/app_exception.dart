import 'package:dio/dio.dart';

import '../constants/app_strings.dart';

/// The single error type that leaves the data layer.
///
/// [message] is always safe to show to the user. Providers should never
/// show raw exception text (Dio errors, parsing errors) on screen.
class AppException implements Exception {
  final String message;
  final int? statusCode;

  const AppException(this.message, {this.statusCode});

  bool get isUnauthorized => statusCode == 401;

  /// Converts a Dio error into a user-friendly [AppException].
  ///
  /// The server message (`error` or `message` in the JSON body) wins when
  /// present, for example "Admin only".
  factory AppException.fromDio(
    DioException e, {
    String unauthorizedMessage = AppStrings.sessionExpired,
  }) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const AppException(AppStrings.timeout);
      case DioExceptionType.connectionError:
        return const AppException(AppStrings.noInternet);
      default:
        break;
    }

    final status = e.response?.statusCode;
    final serverMessage = _serverMessage(e.response?.data);

    if (status == 401) {
      return AppException(
        serverMessage ?? unauthorizedMessage,
        statusCode: 401,
      );
    }
    if (serverMessage != null) {
      return AppException(serverMessage, statusCode: status);
    }
    if (status != null && status >= 500) {
      return AppException(AppStrings.serverError, statusCode: status);
    }
    return AppException(AppStrings.unknowError, statusCode: status);
  }

  /// Returns a message that is safe to show for any caught error.
  static String messageOf(Object error) =>
      error is AppException ? error.message : AppStrings.unknowError;

  static String? _serverMessage(dynamic data) {
    if (data is! Map) return null;
    final value = data['error'] ?? data['message'];
    if (value is String && value.trim().isNotEmpty) return value.trim();
    return null;
  }

  @override
  String toString() => message;
}
