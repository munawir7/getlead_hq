import 'package:flutter/foundation.dart';
import 'package:getlead_hq/core/constants/country_codes.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/session/safe_change_notifier.dart';
import 'package:getlead_hq/features/auth/domain/usecases/check_session_usecase.dart';
import 'package:getlead_hq/features/auth/domain/usecases/login_usecase.dart';
import 'package:getlead_hq/features/auth/domain/usecases/logout_usecase.dart';

enum LoginStatus { initial, loading, success, failure }

class LoginProvider extends ChangeNotifier with SafeChangeNotifier {
  final LoginUseCase _loginUseCase;
  final CheckSessionUseCase _checkSessionUseCase;
  final LogoutUseCase _logoutUseCase;

  LoginProvider(this._loginUseCase, this._checkSessionUseCase, this._logoutUseCase);

  LoginStatus _status = LoginStatus.initial;
  String? _errorMessage;
  bool _isPinHidden = true;
  bool _isLoggingOut = false;
  String _staffName = '';

  LoginStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isPinHidden => _isPinHidden;
  bool get isLoading => _status == LoginStatus.loading;
  bool get isLoggingOut => _isLoggingOut;

  /// Name of the staff member who just signed in (for the welcome message).
  String get staffName => _staffName;

  void togglePinVisibility() {
    _isPinHidden = !_isPinHidden;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> hasSession() async {
    try {
      return await _checkSessionUseCase();
    } catch (_) {
      // Secure storage can fail on some devices; fall back to the login page.
      return false;
    }
  }

  Future<bool> login({
    CountryCode country = CountryCodes.india,
    required String mobile,
    required String pin,
  }) async {
    if (isLoading) return false;

    _status = LoginStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _loginUseCase(country: country, mobile: mobile, pin: pin);
      _staffName = result.staff.name;
      _status = LoginStatus.success;
      return true;
    } catch (e) {
      _errorMessage = AppException.messageOf(e);
      _status = LoginStatus.failure;
      return false;
    } finally {
      notifyListeners();
    }
  }

  Future<void> logout() async {
    if (_isLoggingOut) return;

    _isLoggingOut = true;
    notifyListeners();

    try {
      await _logoutUseCase();
    } catch (_) {
      // Logout always completes on the phone (the token is cleared in the
      // repository even when the server call fails).
    } finally {
      _isLoggingOut = false;
      _status = LoginStatus.initial;
      _errorMessage = null;
      notifyListeners();
    }
  }
}
