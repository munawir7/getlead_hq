import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  static const String _tokenKey = 'auth_token';

  static const String _nameKey = 'staff_name';

  static const String _roleKey = 'staff_role';

  final FlutterSecureStorage _storage;

  const TokenStorage(this._storage);

  Future<void> saveToken(String token) =>
  _storage.write(key: _tokenKey, value: token);

  Future<void> saveStaff({required String name, required String role}) async {
    await _storage.write(key: _nameKey, value: name);
    await _storage.write(key: _roleKey, value: role);
  }

  Future<String?> readStaffName() => _storage.read(key: _nameKey);

  Future<String?> readStaffRole() => _storage.read(key: _roleKey);

  Future<String?> readToken() => _storage.read(key: _tokenKey);

  Future<void> clearToken() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _nameKey);
    await _storage.delete(key: _roleKey);
  }
}
