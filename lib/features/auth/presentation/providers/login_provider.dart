import 'package:flutter/material.dart';
import 'package:getlead_hq/features/auth/domain/usecases/login_usecase.dart';

enum LoginStatus { initial, loading, success, failure }

class LoginProvider extends ChangeNotifier {
  final LoginUseCase _loginUseCase;

  LoginProvider(this._loginUseCase);

  LoginStatus _status = LoginStatus.initial;
  String? _errorMessage;
  bool _isPinHidden = true;

  LoginStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isPinHidden => _isPinHidden;
  bool get isLoading => _status == LoginStatus.loading;

  void togglePinVisibility() {
    _isPinHidden = !_isPinHidden;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> login({required String mobile, required String pin}) async {
    if (isLoading) return false;

    _status = LoginStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      await _loginUseCase(mobile: mobile, pin: pin);
      _status = LoginStatus.success;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _status = LoginStatus.failure;
      notifyListeners();
      return false;
    }
  }
}