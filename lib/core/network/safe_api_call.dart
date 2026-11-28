import 'package:dio/dio.dart';

import '../constants/app_strings.dart';
import '../error/app_exception.dart';

/// Runs an API call and makes sure only [AppException] can come out of it.
///
/// Every remote datasource wraps its calls with this, so error handling is
/// the same in every feature.
Future<T> safeApiCall<T>(
  Future<T> Function() call, {
  String unauthorizedMessage = AppStrings.sessionExpired,
}) async {
  try {
    return await call();
  } on AppException {
    rethrow;
  } on DioException catch (e) {
    throw mapDioException(e, unauthorizedMessage: unauthorizedMessage);
  } catch (_) {
    // Unexpected JSON shape or parsing problem.
    throw const AppException(AppStrings.unknowError);
  }
}

/// Converts a Dio error into a user-friendly [AppException].
///
/// The server message (`error` or `message` in the JSON body) wins when
/// present, for example "Admin only".
AppException mapDioException(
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
    return AppException(serverMessage ?? unauthorizedMessage, statusCode: 401);
  }
  if (serverMessage != null) {
    return AppException(serverMessage, statusCode: status);
  }
  if (status != null && status >= 500) {
    return AppException(AppStrings.serverError, statusCode: status);
  }
  return AppException(AppStrings.unknowError, statusCode: status);
}

String? _serverMessage(dynamic data) {
  if (data is! Map) return null;
  final value = data['error'] ?? data['message'];
  if (value is String && value.trim().isNotEmpty) return value.trim();
  return null;
}
