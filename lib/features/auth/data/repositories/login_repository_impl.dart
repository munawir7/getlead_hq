import 'package:getlead_hq/features/auth/data/datasources/login_remote_datasource.dart';
import 'package:getlead_hq/features/auth/domain/entities/login_entity.dart';
import 'package:getlead_hq/features/auth/domain/repositories/login_repository.dart';
import 'package:getlead_hq/core/storage/token_storage.dart';
import 'package:getlead_hq/core/storage/recent_mobile_storage.dart';
//import 'package:flutter/foundation.dart';

class LoginRepositoryImpl implements LoginRepository {
  final LoginRemoteDatasource _remoteDataSource;
  final TokenStorage _tokenStorage;
  final RecentMobileStorage _recentMobileStorage;

  LoginRepositoryImpl(this._remoteDataSource, this._tokenStorage, this._recentMobileStorage);

  @override  
  
  Future<LoginEntity> login({
  required String mobile,
  required String pin,
}) async {
  final result = await _remoteDataSource.login(mobile: mobile, pin: pin);
  await _tokenStorage.saveToken(result.token);
  await _tokenStorage.saveStaff(
    name: result.staff.name, 
    role: result.staff.role);
  await _recentMobileStorage.saveMobile(mobile);
 // debugPrint('TOKEN CHECK -> ${await _tokenStorage.readToken()}');
  return result;
}

}