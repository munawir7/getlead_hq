import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class RecentMobileStorage {
  static String _mobileKey = 'recent_mobile';

  final FlutterSecureStorage _storage;
  RecentMobileStorage(this._storage);

  Future<void> saveMobile(String mobile) =>
  _storage.write(key: _mobileKey, value: mobile);

  Future<String?> readMobile() => _storage.read(key: _mobileKey);
}