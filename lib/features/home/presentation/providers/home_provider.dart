import 'package:flutter/foundation.dart';
import 'package:getlead_hq/core/session/safe_change_notifier.dart';
import 'package:getlead_hq/core/storage/token_storage.dart';
import 'package:getlead_hq/core/utils/role_helper.dart';

class HomeProvider extends ChangeNotifier with SafeChangeNotifier {
  final TokenStorage _tokenStorage;

  HomeProvider(this._tokenStorage);

  String _staffName = '';
  String _staffRole = '';
  int _currentIndex = 0;

  String get staffName => _staffName;
  String get staffRole => _staffRole;

  /// Admin-only options (for example the owner filter on Assets).
  bool get isAdmin => isAdminRole(_staffRole);
  int get currentIndex => _currentIndex;

  /// Called every time Home opens (after login or app start), so a new
  /// login never shows the previous user's name or tab.
  Future<void> start() async {
    _currentIndex = 0;
    try {
      _staffName = await _tokenStorage.readStaffName() ?? '';
      _staffRole = await _tokenStorage.readStaffRole() ?? '';
    } catch (_) {
      _staffName = '';
      _staffRole = '';
    }
    notifyListeners();
  }

  void changeTab(int index) {
    if (index == _currentIndex) return;
    _currentIndex = index;
    notifyListeners();
  }
}
