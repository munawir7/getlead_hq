import 'package:flutter/foundation.dart';
import 'package:getlead_hq/core/session/safe_change_notifier.dart';
import 'package:getlead_hq/core/storage/token_storage.dart';

class HomeProvider extends ChangeNotifier with SafeChangeNotifier {
  /// Bottom tab indexes.
  static const int myTasksTab = 0;
  static const int dailyReportTab = 1;
  static const int assetsTab = 2;
  static const int staffTab = 3;

  final TokenStorage _tokenStorage;

  HomeProvider(this._tokenStorage);

  String _staffName = '';
  String _staffRole = '';
  int _currentIndex = 0;

  String get staffName => _staffName;
  String get staffRole => _staffRole;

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

  /// How often each tab was tapped while already open. The open page
  /// watches its own count and refreshes when it goes up.
  final Map<int, int> _reselects = {};

  int reselectCount(int tab) => _reselects[tab] ?? 0;

  /// Opens [index]; tapping the tab that is already open refreshes it.
  void changeTab(int index) {
    if (index == _currentIndex) {
      _reselects[index] = reselectCount(index) + 1;
    } else {
      _currentIndex = index;
    }
    notifyListeners();
  }
}
