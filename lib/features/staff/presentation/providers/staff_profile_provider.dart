import 'package:flutter/foundation.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/session/safe_change_notifier.dart';
import 'package:getlead_hq/features/staff/domain/entities/staff_profile_entity.dart';
import 'package:getlead_hq/features/staff/domain/usecases/change_pin_usecase.dart';
import 'package:getlead_hq/features/staff/domain/usecases/get_my_profile_usecase.dart';

class StaffProfileProvider extends ChangeNotifier with SafeChangeNotifier {
  final GetMyProfileUseCase _getMyProfile;
  final ChangePinUseCase _changePin;

  StaffProfileProvider(this._getMyProfile, this._changePin);

  StaffProfileEntity? _profile;
  bool _isLoading = false;
  String? _error;

  bool _isChangingPin = false;
  String? _pinError;

  StaffProfileEntity? get profile => _profile;
  bool get isLoading => _isLoading;
  String? get error => _error;

  bool get isChangingPin => _isChangingPin;

  /// Reason the last PIN change failed, safe to show to the user.
  String? get pinError => _pinError;

  Future<void> load({bool silent = false}) async {
    if (_isLoading) return;

    _isLoading = !silent;
    if (!silent) _error = null;
    notifyListeners();

    try {
      _profile = await _getMyProfile();
      _error = null;
    } catch (e) {
      if (!silent) _error = AppException.messageOf(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Returns true when the new PIN was saved.
  Future<bool> changePin({required String newPin, required String confirmPin}) async {
    if (_isChangingPin) return false;

    _isChangingPin = true;
    _pinError = null;
    notifyListeners();

    try {
      await _changePin(newPin: newPin, confirmPin: confirmPin);
      return true;
    } catch (e) {
      _pinError = AppException.messageOf(e);
      return false;
    } finally {
      _isChangingPin = false;
      notifyListeners();
    }
  }

  void clearPinError() {
    if (_pinError == null) return;
    _pinError = null;
    notifyListeners();
  }
}
