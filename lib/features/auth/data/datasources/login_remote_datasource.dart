import 'package:dio/dio.dart';
import 'package:getlead_hq/core/constants/api_constants.dart';
import 'package:getlead_hq/features/auth/data/models/login_model.dart';
import 'package:flutter/foundation.dart';

abstract class LoginRemoteDatasource {
  Future<LoginModel> login({required String mobile, required String pin});

}

class LoginRemoteDatasourceImpl implements LoginRemoteDatasource{
  final Dio _dio;

  LoginRemoteDatasourceImpl(this._dio);

  @override
  Future<LoginModel> login({
    required String mobile,
    required String pin,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.login,
        data: {'mobile': mobile, 'pin': pin}
      );
      final data = response.data as Map<String, dynamic>;
      debugPrint('LOGIN SUCCES -> $data');

      if (data['ok'] != true){
        throw Exception(data['error'] ?? 'Login failed');
      }
      return LoginModel.fromJson(data);
    } on DioException catch (e){
      debugPrint(
       'LOGIN ERROR -> type: ${e.type}, status: ${e.response?.statusCode}, '
       'message: ${e.message}, error: ${e.error}, '
       'url: ${e.requestOptions.uri}, '
       'location: ${e.response?.headers.value('location')}',
       );
      final data = e.response?.data;
      if (data is Map<String, dynamic> && data['error'] != null){
        throw Exception(data['error']);
      }
      if (e.response?.statusCode == 401) {
  throw Exception('Invalid credentials. Please check your PIN.');
      }
       throw Exception('Request failed (${e.response?.statusCode}): ${e.type}');
    }
  }
} 