import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/error/app_exception.dart';

/// The login token and the logged-in staff member's name and role, kept in
/// the phone's secure storage (Android Keystore / iOS Keychain).
///
/// Secure storage can fail on some devices (for example after a backup
/// restore or a Keystore reset):
/// - a failed read counts as "nothing saved", so the user simply logs in;
/// - a failed save throws an [AppException] that is safe to show;
/// - [clearToken] never throws and always tries to remove the token.
class TokenStorage {
  static const String _tokenKey = 'auth_token';

  static const String _nameKey = 'staff_name';

  static const String _roleKey = 'staff_role';

  final FlutterSecureStorage _storage;

  const TokenStorage(this._storage);

  Future<void> saveToken(String token) => _write(_tokenKey, token);

  Future<void> saveStaff({required String name, required String role}) async {
    await _write(_nameKey, name);
    await _write(_roleKey, role);
  }

  Future<String?> readStaffName() => _read(_nameKey);

  Future<String?> readStaffRole() => _read(_roleKey);

  Future<String?> readToken() => _read(_tokenKey);

  /// Removes the login. If the token itself cannot be removed, the whole
  /// app storage is wiped, so a logged-out phone never keeps a valid token.
  Future<void> clearToken() async {
    final tokenRemoved = await _delete(_tokenKey);
    await _delete(_nameKey);
    await _delete(_roleKey);
    if (!tokenRemoved) {
      try {
        await _storage.deleteAll();
      } catch (_) {
        // Nothing more can be done; the server-side logout still ran.
      }
    }
  }

  Future<String?> _read(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (_) {
      return null;
    }
  }

  Future<void> _write(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } catch (_) {
      throw const AppException(AppStrings.storageError);
    }
  }

  Future<bool> _delete(String key) async {
    try {
      await _storage.delete(key: key);
      return true;
    } catch (_) {
      return false;
    }
  }
}
