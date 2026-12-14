import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The last number used to log in, offered on the next login.
class RecentMobileStorage {
  final String _mobileKey = 'recent_mobile';
  final String _countryKey = 'recent_country';

  final FlutterSecureStorage _storage;
  RecentMobileStorage(this._storage);

  /// [countryIsoCode]: e.g. "IN", so the same country is picked next time.
  Future<void> saveMobile(String mobile, {String? countryIsoCode}) async {
    await _storage.write(key: _mobileKey, value: mobile);
    if (countryIsoCode != null) await _storage.write(key: _countryKey, value: countryIsoCode);
  }

  Future<String?> readMobile() => _storage.read(key: _mobileKey);

  Future<String?> readCountry() => _storage.read(key: _countryKey);
}
