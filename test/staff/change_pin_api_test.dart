import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/storage/token_storage.dart';
import 'package:getlead_hq/features/staff/data/datasources/staff_api_datasource.dart';
import 'package:getlead_hq/features/staff/data/datasources/staff_sample_datasource.dart';

void main() {
  final fallback = StaffSampleDatasource(const TokenStorage(FlutterSecureStorage()));

  /// Records the request and answers with [body] / [statusCode].
  (Dio, List<RequestOptions>) dioReturning(Object? body, {int statusCode = 200}) {
    final requests = <RequestOptions>[];
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          final response = Response(requestOptions: options, data: body, statusCode: statusCode);
          if (statusCode >= 400) {
            handler.reject(
              DioException.badResponse(
                statusCode: statusCode,
                requestOptions: options,
                response: response,
              ),
            );
          } else {
            handler.resolve(response);
          }
        },
      ),
    );
    return (dio, requests);
  }

  test('Change PIN posts new_pin + new_pin_confirmation to /auth/change-pin', () async {
    final (dio, requests) = dioReturning({'ok': true, 'message': 'PIN changed successfully'});

    await StaffApiDatasource(dio, fallback: fallback).changePin(newPin: '1234');

    final request = requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/auth/change-pin');
    expect(request.data, {'new_pin': '1234', 'new_pin_confirmation': '1234'});
  });

  test('a rejected change shows the server reason', () async {
    final (dio, _) = dioReturning({
      'ok': false,
      'message': 'The new pin must be 4 digits.',
    }, statusCode: 422);

    expect(
      StaffApiDatasource(dio, fallback: fallback).changePin(newPin: '1234'),
      throwsA(isA<AppException>()),
    );
  });
}
