import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/constants/country_codes.dart';

/// Input rules shared by forms (inline errors) and use cases (the final
/// check before a request). Pure Dart, so the domain layer can use them.
/// Each returns the error message, or null when the value is fine.
abstract final class Validators {
  static final RegExp _digitsOnly = RegExp(r'^\d+$');

  /// Mobile number without the country code, with the right number of
  /// digits for [country] (10 for India).
  static String? mobile(String? value, {CountryCode country = CountryCodes.india}) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return AppStrings.mobileRequired;
    if (text.length < country.minLength ||
        text.length > country.maxLength ||
        !_digitsOnly.hasMatch(text)) {
      return AppStrings.mobileInvalidFor(country.minLength, country.maxLength);
    }
    return null;
  }

  /// 4-digit login PIN.
  static String? pin(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return AppStrings.pinRequired;
    if (text.length != 4 || !_digitsOnly.hasMatch(text)) {
      return AppStrings.pinInvalid;
    }
    return null;
  }

  /// A task needs a title (spaces only do not count).
  static String? taskTitle(String? value) =>
      (value?.trim() ?? '').isEmpty ? AppStrings.taskTitleRequired : null;
}
