import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/error/app_exception.dart';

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
  } catch (e) {
    // Unexpected JSON shape or parsing problem. Only the error type is
    // logged (debug builds only): never the reply, which holds user data.
    if (kDebugMode) debugPrint('safeApiCall: unexpected ${e.runtimeType}');
    throw const AppException(AppStrings.unknowError);
  }
}

/// Converts a Dio error into a user-friendly [AppException].
///
/// The server message (`error` or `message` in the JSON body) is shown when
/// it is a short, plain sentence (for example "Admin only"). Server errors
/// (5xx), HTML pages and long technical text (stack traces, SQL) are never
/// shown; the user gets a general message instead.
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
    case DioExceptionType.badCertificate:
      return const AppException(AppStrings.insecureConnection);
    default:
      break;
  }

  final status = e.response?.statusCode;

  if (status != null && status >= 500) {
    return AppException(AppStrings.serverError, statusCode: status);
  }

  final serverMessage = _serverMessage(e.response?.data);

  if (status == 401) {
    return AppException(serverMessage ?? unauthorizedMessage, statusCode: 401);
  }
  if (serverMessage != null) {
    return AppException(serverMessage, statusCode: status);
  }
  // No usable reason from the server: a clear sentence per common case.
  final fallback = switch (status) {
    403 => AppStrings.noPermission,
    404 => AppStrings.notFound,
    408 => AppStrings.timeout,
    422 => AppStrings.checkDetails,
    429 => AppStrings.tooManyRequests,
    _ => AppStrings.unknowError,
  };
  return AppException(fallback, statusCode: status);
}

/// Longest server message shown as it is; anything longer is technical.
const int _maxServerMessageLength = 200;

final RegExp _technicalText = RegExp(
  r'<[a-z!/]|SQLSTATE|Exception|Stack trace|\.php|\bat line\b',
  caseSensitive: false,
);

String? _serverMessage(dynamic data) {
  if (data is! Map) return null;
  final value = data['error'] ?? data['message'];
  if (value is! String) return null;
  final text = value.trim();
  if (text.isEmpty || text.length > _maxServerMessageLength || _technicalText.hasMatch(text)) {
    return null;
  }
  return text;
}
