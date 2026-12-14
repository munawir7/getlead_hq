import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/constants/country_codes.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/storage/recent_mobile_storage.dart';
import 'package:getlead_hq/core/storage/token_storage.dart';
import 'package:getlead_hq/features/auth/data/datasources/login_remote_datasource.dart';
import 'package:getlead_hq/features/auth/domain/entities/login_entity.dart';
import 'package:getlead_hq/features/auth/domain/repositories/login_repository.dart';

class LoginRepositoryImpl implements LoginRepository {
  final LoginRemoteDatasource _remoteDataSource;
  final TokenStorage _tokenStorage;
  final RecentMobileStorage _recentMobileStorage;

  LoginRepositoryImpl(this._remoteDataSource, this._tokenStorage, this._recentMobileStorage);

  @override
  Future<LoginEntity> login({
    required CountryCode country,
    required String mobile,
    required String pin,
  }) async {
    final result = await _remoteDataSource.login(
      countryCode: country.dialCode,
      mobile: mobile,
      pin: pin,
    );
    try {
      // The old user's name and role are replaced together with the token.
      await _tokenStorage.saveToken(result.token);
      await _tokenStorage.saveStaff(name: result.staff.name, role: result.staff.role);
    } catch (_) {
      // Never leave half a login on the phone (a token without its user).
      await _tokenStorage.clearToken();
      throw const AppException(AppStrings.storageError);
    }
    try {
      await _recentMobileStorage.saveMobile(mobile, countryIsoCode: country.isoCode);
    } catch (_) {
      // Only a convenience for the next login; not a reason to fail.
    }
    return result;
  }

  @override
  Future<bool> hasSession() async {
    final token = await _tokenStorage.readToken();
    return token != null && token.isNotEmpty;
  }

  @override
  Future<void> logout() async {
    try {
      await _remoteDataSource.logout();
    } catch (_) {
      // The server call is best effort. The user must be able to log out
      // even when offline or when the token is already expired.
    } finally {
      await _tokenStorage.clearToken();
    }
  }
}
