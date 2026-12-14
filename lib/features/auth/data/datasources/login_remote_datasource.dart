import 'package:dio/dio.dart';
import 'package:getlead_hq/core/constants/api_constants.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/network/safe_api_call.dart';
import 'package:getlead_hq/features/auth/data/models/login_model.dart';

abstract class LoginRemoteDatasource {
  /// [countryCode]: dialling code digits, e.g. "91".
  Future<LoginModel> login({
    required String countryCode,
    required String mobile,
    required String pin,
  });

  Future<void> logout();
}

class LoginRemoteDatasourceImpl implements LoginRemoteDatasource {
  final Dio _dio;

  LoginRemoteDatasourceImpl(this._dio);

  @override
  Future<LoginModel> login({
    required String countryCode,
    required String mobile,
    required String pin,
  }) {
    return safeApiCall(() async {
      final response = await _dio.post(
        ApiConstants.login,
        data: {'country_code': countryCode, 'mobile': mobile, 'pin': pin},
      );
      return LoginModel.fromJson(response.data as Map<String, dynamic>);
    }, unauthorizedMessage: AppStrings.invalidCredentials);
  }

  @override
  Future<void> logout() {
    return safeApiCall(() => _dio.post(ApiConstants.logout));
  }
}
