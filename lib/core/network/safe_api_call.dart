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
    throw AppException.fromDio(e, unauthorizedMessage: unauthorizedMessage);
  } catch (_) {
    // Unexpected JSON shape or parsing problem.
    throw const AppException(AppStrings.unknowError);
  }
}
