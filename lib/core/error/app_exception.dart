import 'package:getlead_hq/core/constants/app_strings.dart';

/// The single error type that leaves the data and domain layers.
///
/// [message] is always safe to show to the user. Providers should never
/// show raw exception text (Dio errors, parsing errors) on screen.
///
/// Pure Dart (no Dio) so use cases can throw it for business rules.
/// Network errors are converted in `core/network/safe_api_call.dart`.
class AppException implements Exception {
  final String message;
  final int? statusCode;

  const AppException(this.message, {this.statusCode});

  bool get isUnauthorized => statusCode == 401;

  /// Returns a message that is safe to show for any caught error.
  static String messageOf(Object error) =>
      error is AppException ? error.message : AppStrings.unknowError;

  @override
  String toString() => message;
}
