import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/features/staff/domain/repositories/staff_repository.dart';

/// Rules for a new login PIN, as on the web "Change Password" popup:
/// - exactly 4 digits
/// - both fields must match
class ChangePinUseCase {
  static final RegExp _fourDigits = RegExp(r'^\d{4}$');

  final StaffRepository repository;

  const ChangePinUseCase(this.repository);

  Future<void> call({required String newPin, required String confirmPin}) {
    final pin = newPin.trim();
    if (!_fourDigits.hasMatch(pin)) {
      throw const AppException(AppStrings.pinMustBeFourDigits);
    }
    if (confirmPin.trim() != pin) {
      throw const AppException(AppStrings.pinsDoNotMatch);
    }
    return repository.changePin(newPin: pin);
  }
}
