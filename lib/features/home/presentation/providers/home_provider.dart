import 'package:flutter/foundation.dart';
import 'package:getlead_hq/core/storage/token_storage.dart';

class HomeProvider extends ChangeNotifier{
  final TokenStorage _tokenStorage;

  HomeProvider(this._tokenStorage);

  String _staffName = '';

  String get staffName => _staffName;

  Future<void> loadStaffName() async{
    _staffName = await _tokenStorage.readStaffName() ?? '';
    notifyListeners();
  }
  int _currentIndex = 0;

  int get currentIndex => _currentIndex;

  void changeTab(int index) {
    if (index == _currentIndex) return;
    _currentIndex = index;
    notifyListeners();
  }


}