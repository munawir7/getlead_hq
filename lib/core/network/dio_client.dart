import 'package:dio/dio.dart';
import 'package:getlead_hq/core/constants/api_contants.dart';

class DioClient {
  DioClient._();

  static Dio create(){
    return Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        headers: {'Accept': 'application/json'},
      )
    );
  }
}